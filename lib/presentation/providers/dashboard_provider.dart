import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../data/models/dashboard_snapshot.dart';
import '../../data/models/transaction.dart';
import '../../data/repositories/finance_repository.dart';
import '../../data/services/mock_api_service.dart';

enum LoadState { idle, loading, ready, error }

class DashboardProvider extends ChangeNotifier {
  DashboardProvider(this._repository);

  final FinanceRepository _repository;

  final List<StreamSubscription<dynamic>> _subs = [];

  LoadState _state = LoadState.idle;
  String? _error;
  double _balance = 0;
  List<Transaction> _transactions = const [];
  TimeFilter _filter = TimeFilter.weekly;
  bool _connected = true;
  bool _disposed = false;

  LoadState get state => _state;
  String? get error => _error;
  double get balance => _balance;
  List<Transaction> get transactions => _transactions;
  TimeFilter get filter => _filter;
  bool get isConnected => _connected;
  String get userName => _repository.user.name;

  List<SpendPoint> get spendSeries => _repository.spendSeries(_filter);

  Future<void> initialize() async {
    _state = LoadState.loading;
    _error = null;
    _safeNotify();
    try {
      await _repository.connect();
      _balance = _repository.currentBalance;
      _transactions = await _repository.fetchTransactions(_filter);
      _connected = _repository.isConnected;
      _state = LoadState.ready;
      _bindStreams();
    } on ApiDisconnectedException catch (e) {
      _state = LoadState.error;
      _error = e.message;
    } catch (e) {
      _state = LoadState.error;
      _error = e.toString();
    }
    _safeNotify();
  }

  void _bindStreams() {
    for (final sub in _subs) {
      sub.cancel();
    }
    _subs.clear();

    _subs.add(
      _repository.balanceStream.listen((value) {
        if (_balance == value) return;
        _balance = value;
        _safeNotify();
      }),
    );
    _subs.add(
      _repository.transactionsStream.listen((value) {
        if (listEquals(_transactions, value)) return;
        _transactions = value;
        _safeNotify();
      }),
    );
    _subs.add(
      _repository.connectionStream.listen((value) {
        if (_connected == value) return;
        _connected = value;
        _safeNotify();
      }),
    );
  }

  Future<void> setFilter(TimeFilter filter) async {
    if (_filter == filter) return;
    _filter = filter;
    _safeNotify();
    try {
      _transactions = await _repository.fetchTransactions(filter);
      _error = null;
      _safeNotify();
    } on ApiDisconnectedException catch (e) {
      _error = e.message;
      _safeNotify();
    }
  }

  Future<void> retry() => initialize();

  void _safeNotify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    for (final sub in _subs) {
      sub.cancel();
    }
    _subs.clear();
    super.dispose();
  }
}
