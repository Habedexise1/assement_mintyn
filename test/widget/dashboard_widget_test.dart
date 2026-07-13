import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:testt/data/models/transaction.dart';
import 'package:testt/data/repositories/finance_repository.dart';
import 'package:testt/data/services/mock_api_service.dart';
import 'package:testt/presentation/providers/dashboard_provider.dart';
import 'package:testt/presentation/widgets/bank_card_widgets.dart';
import 'package:testt/presentation/widgets/transaction_tile.dart';
import 'package:testt/data/models/dashboard_snapshot.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('TransactionTile shows signed amount color', (tester) async {
    final credit = Transaction(
      id: '1',
      title: 'E wallet',
      amount: 100,
      type: TransactionType.credit,
      category: TransactionCategory.eWallet,
      timestamp: DateTime(2024, 12, 12, 12, 10),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: TransactionTile(transaction: credit)),
      ),
    );

    expect(find.text('E wallet'), findsOneWidget);
    expect(find.text('+ 100'), findsOneWidget);
  });

  testWidgets('BalanceCard renders actions', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: BalanceCard(balance: 1154),
        ),
      ),
    );

    expect(find.textContaining('Total Balance'), findsOneWidget);
    expect(find.text('Add Cash'), findsOneWidget);
    expect(find.textContaining('1,154'), findsOneWidget);
  });

  test('DashboardProvider initializes with mocked data', () async {
    final api = MockApiService(
      liveUpdateInterval: const Duration(days: 1),
      firstDisconnectAfter: const Duration(days: 1),
    );
    final repo = FinanceRepository(api);
    final dashboard = DashboardProvider(repo);

    await dashboard.initialize();

    expect(dashboard.state, LoadState.ready);
    expect(dashboard.userName, 'Tayyab Sohail');
    expect(dashboard.transactions, isNotEmpty);
    expect(dashboard.balance, 1154);

    await dashboard.setFilter(TimeFilter.today);
    expect(dashboard.filter, TimeFilter.today);
    expect(dashboard.transactions.length, lessThanOrEqualTo(2));

    dashboard.dispose();
    await repo.dispose();
  });
}
