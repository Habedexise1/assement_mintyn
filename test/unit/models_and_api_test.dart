import 'package:flutter_test/flutter_test.dart';
import 'package:testt/core/utils/currency_format.dart';
import 'package:testt/data/models/payment_card.dart';
import 'package:testt/data/models/transaction.dart';
import 'package:testt/data/services/mock_api_service.dart';

MockApiService _stableApi() => MockApiService(
      liveUpdateInterval: const Duration(days: 1),
      firstDisconnectAfter: const Duration(days: 1),
    );

void main() {
  group('CurrencyFormat', () {
    test('formats dollars with suffix', () {
      expect(CurrencyFormat.dollars(1200), '1,200\$');
    });

    test('formats signed amounts', () {
      expect(CurrencyFormat.amount(100, showSign: true), '+ 100');
      expect(CurrencyFormat.amount(-100, showSign: true), '- 100');
    });
  });

  group('PaymentCard', () {
    test('masks and reveals card details', () {
      const card = PaymentCard(
        id: '1',
        holderName: 'Tayyab Sohail',
        lastFour: '3466',
        validThru: '12 / 02 / 2024',
        cvv: '663',
        isPhysical: true,
        balance: 100,
      );

      expect(card.maskedNumber, contains('3466'));
      expect(card.maskedNumber, contains('••••'));
      expect(card.displayCvv, '•••');

      final revealed = card.copyWith(revealDetails: true);
      expect(revealed.displayCvv, '663');
      expect(revealed.maskedNumber.startsWith('4532'), isTrue);
    });
  });

  group('MockApiService', () {
    test('connect seeds transactions and cards', () async {
      final api = _stableApi();
      await api.connect();

      expect(api.currentTransactions, isNotEmpty);
      expect(api.cards.length, greaterThanOrEqualTo(3));
      expect(api.user.name, 'Tayyab Sohail');

      await api.dispose();
    });

    test('emits live balance updates while connected', () async {
      final api = MockApiService(
        liveUpdateInterval: const Duration(milliseconds: 50),
        firstDisconnectAfter: const Duration(days: 1),
      );
      await api.connect();
      final start = api.currentBalance;
      final next = await api.balanceStream.first
          .timeout(const Duration(seconds: 2));
      expect(next, isNot(equals(start)));
      await api.dispose();
    });

    test('disconnects then reconnects with backoff', () async {
      final api = MockApiService(
        liveUpdateInterval: const Duration(days: 1),
        firstDisconnectAfter: const Duration(milliseconds: 80),
        maxBackoff: const Duration(milliseconds: 120),
      );
      await api.connect();
      expect(api.isConnected, isTrue);

      final offline = await api.connectionStream
          .firstWhere((c) => c == false)
          .timeout(const Duration(seconds: 2));
      expect(offline, isFalse);

      final online = await api.connectionStream
          .firstWhere((c) => c == true)
          .timeout(const Duration(seconds: 2));
      expect(online, isTrue);
      expect(api.isConnected, isTrue);

      await api.dispose();
    });

    test('transaction credit flag', () {
      final tx = Transaction(
        id: '1',
        title: 'E wallet',
        amount: 100,
        type: TransactionType.credit,
        category: TransactionCategory.eWallet,
        timestamp: DateTime(2024, 12, 12),
      );
      expect(tx.isCredit, isTrue);
    });
  });
}
