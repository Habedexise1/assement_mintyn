import 'package:flutter/foundation.dart';

import '../../data/models/dashboard_snapshot.dart';
import '../../data/models/payment_card.dart';
import '../../data/repositories/finance_repository.dart';
import '../../data/services/mock_api_service.dart';

enum CardTypeTab { physical, virtual }

class CardsProvider extends ChangeNotifier {
  CardsProvider(this._repository);

  final FinanceRepository _repository;

  CardTypeTab _tab = CardTypeTab.physical;
  int _selectedIndex = 1;
  TimeFilter _spendFilter = TimeFilter.weekly;
  String? _error;

  CardTypeTab get tab => _tab;
  int get selectedIndex => _selectedIndex;
  TimeFilter get spendFilter => _spendFilter;
  String? get error => _error;

  List<PaymentCard> get cards {
    final physical = _tab == CardTypeTab.physical;
    return _repository.cards.where((c) => c.isPhysical == physical).toList();
  }

  PaymentCard? get selectedCard {
    final list = cards;
    if (list.isEmpty) return null;
    final index = _selectedIndex.clamp(0, list.length - 1);
    return list[index];
  }

  int get physicalCount =>
      _repository.cards.where((c) => c.isPhysical).length;
  int get virtualCount =>
      _repository.cards.where((c) => !c.isPhysical).length;

  List<SpendPoint> get spendSeries =>
      _repository.spendSeries(_spendFilter);

  void setTab(CardTypeTab tab) {
    if (_tab == tab) return;
    _tab = tab;
    _selectedIndex = 0;
    notifyListeners();
  }

  void setSelectedIndex(int index) {
    if (_selectedIndex == index) return;
    _selectedIndex = index;
    notifyListeners();
  }

  void setSpendFilter(TimeFilter filter) {
    if (_spendFilter == filter) return;
    _spendFilter = filter;
    notifyListeners();
  }

  Future<void> toggleFrozen() async {
    final card = selectedCard;
    if (card == null) return;
    await _update(card.copyWith(isFrozen: !card.isFrozen));
  }

  Future<void> toggleReveal() async {
    final card = selectedCard;
    if (card == null) return;
    await _update(card.copyWith(revealDetails: !card.revealDetails));
  }

  Future<void> updateSetting({
    bool? changePin,
    bool? qrPayment,
    bool? onlineShopping,
    bool? tapPay,
  }) async {
    final card = selectedCard;
    if (card == null) return;
    await _update(
      card.copyWith(
        changePin: changePin,
        qrPayment: qrPayment,
        onlineShopping: onlineShopping,
        tapPay: tapPay,
      ),
    );
  }

  Future<void> _update(PaymentCard card) async {
    try {
      await _repository.updateCard(card);
      _error = null;
      notifyListeners();
    } on ApiDisconnectedException catch (e) {
      _error = e.message;
      notifyListeners();
    }
  }
}
