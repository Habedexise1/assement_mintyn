import 'dart:async';

import '../models/dashboard_snapshot.dart';
import '../models/payment_card.dart';
import '../models/transaction.dart';
import '../models/user_profile.dart';

/// Simulates a remote API with fixed mock data.
class MockApiService {
  MockApiService();

  final _balanceController = StreamController<double>.broadcast();
  final _transactionsController =
      StreamController<List<Transaction>>.broadcast();
  final _connectionController = StreamController<bool>.broadcast();

  bool _connected = true;

  double _balance = 1154;
  late List<Transaction> _transactions;
  late List<PaymentCard> _cards;
  late UserProfile _user;

  Stream<double> get balanceStream => _balanceController.stream;
  Stream<List<Transaction>> get transactionsStream =>
      _transactionsController.stream;
  Stream<bool> get connectionStream => _connectionController.stream;

  bool get isConnected => _connected;
  double get currentBalance => _balance;
  List<Transaction> get currentTransactions =>
      List.unmodifiable(_transactions);
  List<PaymentCard> get cards => List.unmodifiable(_cards);
  UserProfile get user => _user;

  Future<void> connect() async {
    await Future<void>.delayed(const Duration(milliseconds: 350));
    _seed();
    _connected = true;
    _connectionController.add(true);
    _balanceController.add(_balance);
    _transactionsController.add(_transactions);
  }

  void _seed() {
    _user = const UserProfile(
      name: 'Tayyab Sohail',
      email: 'tayyabsohailbd@gmail.com',
      role: 'UX/UI Designer',
      avatarUrl: 'https://i.pravatar.cc/150?img=12',
    );

    final base = DateTime(2024, 12, 12, 12, 10);
    _transactions = [
      Transaction(
        id: 't1',
        title: 'E wallet',
        amount: 100,
        type: TransactionType.credit,
        category: TransactionCategory.eWallet,
        timestamp: base,
      ),
      Transaction(
        id: 't2',
        title: 'Online Shopping',
        amount: 100,
        type: TransactionType.debit,
        category: TransactionCategory.onlineShopping,
        timestamp: base,
      ),
      Transaction(
        id: 't3',
        title: 'E wallet',
        amount: 100,
        type: TransactionType.credit,
        category: TransactionCategory.transfer,
        timestamp: base,
      ),
      Transaction(
        id: 't4',
        title: 'Banking Fee',
        amount: 100,
        type: TransactionType.credit,
        category: TransactionCategory.bankingFee,
        timestamp: base,
      ),
      Transaction(
        id: 't5',
        title: 'Saving',
        amount: 300,
        type: TransactionType.debit,
        category: TransactionCategory.saving,
        timestamp: base,
      ),
    ];

    _cards = [
      const PaymentCard(
        id: 'c1',
        holderName: 'Tayyab Sohail',
        lastFour: '8821',
        validThru: '09 / 08 / 2026',
        cvv: '441',
        isPhysical: true,
        balance: 860,
      ),
      const PaymentCard(
        id: 'c2',
        holderName: 'Tayyab Sohail',
        lastFour: '3466',
        validThru: '12 / 02 / 2024',
        cvv: '663',
        isPhysical: true,
        balance: 1200,
      ),
      const PaymentCard(
        id: 'c3',
        holderName: 'Tayyab Sohail',
        lastFour: '9012',
        validThru: '03 / 11 / 2027',
        cvv: '219',
        isPhysical: true,
        balance: 450,
      ),
      const PaymentCard(
        id: 'c4',
        holderName: 'Tayyab Sohail',
        lastFour: '7744',
        validThru: '01 / 05 / 2028',
        cvv: '118',
        isPhysical: false,
        balance: 320,
      ),
    ];
  }

  List<SpendPoint> spendSeriesFor(TimeFilter filter) {
    switch (filter) {
      case TimeFilter.weekly:
      case TimeFilter.monthly:
        return const [
          SpendPoint(label: 'Jan', value: 2100),
          SpendPoint(label: 'Feb', value: 3657),
          SpendPoint(label: 'Mar', value: 1800),
          SpendPoint(label: 'Apr', value: 4200),
          SpendPoint(label: 'May', value: 2900),
          SpendPoint(label: 'Jun', value: 5100),
        ];
      case TimeFilter.today:
        return const [
          SpendPoint(label: 'Jan', value: 400),
          SpendPoint(label: 'Feb', value: 900),
          SpendPoint(label: 'Mar', value: 600),
          SpendPoint(label: 'Apr', value: 1200),
          SpendPoint(label: 'May', value: 800),
          SpendPoint(label: 'Jun', value: 1500),
        ];
      case TimeFilter.year:
        return const [
          SpendPoint(label: 'Jan', value: 8200),
          SpendPoint(label: 'Feb', value: 3657),
          SpendPoint(label: 'Mar', value: 9100),
          SpendPoint(label: 'Apr', value: 7600),
          SpendPoint(label: 'May', value: 10200),
          SpendPoint(label: 'Jun', value: 11800),
        ];
    }
  }

  List<String> get recentTransferAvatars => const [
        'https://i.pravatar.cc/150?img=11',
        'https://i.pravatar.cc/150?img=5',
        'https://i.pravatar.cc/150?img=32',
        'https://i.pravatar.cc/150?img=47',
      ];

  Future<List<Transaction>> fetchTransactions({
    TimeFilter filter = TimeFilter.weekly,
  }) async {
    await _ensureConnected();
    await Future<void>.delayed(const Duration(milliseconds: 200));
    // Filters are mocked — weekly returns the full seeded list.
    switch (filter) {
      case TimeFilter.today:
        return _transactions.take(2).toList();
      case TimeFilter.monthly:
      case TimeFilter.weekly:
      case TimeFilter.year:
        return List.unmodifiable(_transactions);
    }
  }

  Future<PaymentCard> updateCard(PaymentCard card) async {
    await _ensureConnected();
    final index = _cards.indexWhere((c) => c.id == card.id);
    if (index == -1) throw StateError('Card not found');
    _cards = [..._cards]..[index] = card;
    return card;
  }

  Future<UserProfile> updateUser(UserProfile user) async {
    await _ensureConnected();
    _user = user;
    return user;
  }

  Future<void> _ensureConnected() async {
    if (_connected) return;
    throw const ApiDisconnectedException();
  }

  Future<void> dispose() async {
    await _balanceController.close();
    await _transactionsController.close();
    await _connectionController.close();
  }
}

class ApiDisconnectedException implements Exception {
  const ApiDisconnectedException([this.message = 'Disconnected from server']);
  final String message;

  @override
  String toString() => message;
}
