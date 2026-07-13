import 'package:flutter_test/flutter_test.dart';
import 'package:testt/data/repositories/finance_repository.dart';
import 'package:testt/data/services/mock_api_service.dart';
import 'package:testt/presentation/providers/cards_provider.dart';

void main() {
  late MockApiService api;
  late FinanceRepository repo;
  late CardsProvider cards;

  setUp(() async {
    api = MockApiService(
      liveUpdateInterval: const Duration(days: 1),
      firstDisconnectAfter: const Duration(days: 1),
    );
    repo = FinanceRepository(api);
    await api.connect();
    cards = CardsProvider(repo);
  });

  tearDown(() async {
    cards.dispose();
    await repo.dispose();
  });

  test('lists physical cards by default', () {
    expect(cards.tab, CardTypeTab.physical);
    expect(cards.cards, isNotEmpty);
    expect(cards.cards.every((c) => c.isPhysical), isTrue);
    expect(cards.physicalCount, 3);
    expect(cards.virtualCount, 1);
  });

  test('switches to virtual tab', () {
    cards.setTab(CardTypeTab.virtual);
    expect(cards.tab, CardTypeTab.virtual);
    expect(cards.selectedIndex, 0);
    expect(cards.cards.every((c) => !c.isPhysical), isTrue);
  });

  test('toggles freeze and reveal on selected card', () async {
    cards.setSelectedIndex(0);
    final before = cards.selectedCard!;
    expect(before.isFrozen, isFalse);

    await cards.toggleFrozen();
    expect(cards.selectedCard!.isFrozen, isTrue);
    expect(cards.error, isNull);

    await cards.toggleReveal();
    expect(cards.selectedCard!.revealDetails, isTrue);
  });

  test('updateSetting persists toggle values', () async {
    cards.setSelectedIndex(0);
    await cards.updateSetting(onlineShopping: true, tapPay: false);
    expect(cards.selectedCard!.onlineShopping, isTrue);
    expect(cards.selectedCard!.tapPay, isFalse);
  });
}
