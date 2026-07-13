import 'package:flutter_test/flutter_test.dart';
import 'package:testt/core/utils/currency_format.dart';
import 'package:testt/data/models/payment_card.dart';
import 'package:testt/data/models/transaction.dart';
import 'package:testt/data/services/mock_api_service.dart';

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
      final api = MockApiService();
      await api.connect();

      expect(api.currentTransactions, isNotEmpty);
      expect(api.cards.length, greaterThanOrEqualTo(3));
      expect(api.user.name, 'Tayyab Sohail');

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
