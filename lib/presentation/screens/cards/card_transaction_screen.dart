import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/utils/currency_format.dart';
import '../../../data/models/dashboard_snapshot.dart';
import '../../providers/cards_provider.dart';
import '../../providers/dashboard_provider.dart';
import '../../widgets/bank_card_widgets.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/spend_chart_card.dart';
import '../../widgets/transaction_tile.dart';

class CardTransactionScreen extends StatelessWidget {
  const CardTransactionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cards = context.watch<CardsProvider>();
    final dashboard = context.watch<DashboardProvider>();
    final card = cards.selectedCard;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            AppScaffoldHeader(
              title: 'Card Transaction',
              leading: IconButton(
                onPressed: () => Navigator.of(context).maybePop(),
                icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
              ),
              trailing: const CircleIconButton(
                icon: Icons.more_horiz_rounded,
                bordered: true,
              ),
            ),
            Expanded(
              child: ListView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.screen,
                  0,
                  AppSpacing.screen,
                  28,
                ),
                children: [
                  if (card != null)
                    BankCardWidget(card: card)
                        .animate()
                        .fadeIn(duration: 350.ms)
                        .slideY(begin: 0.06, curve: Curves.easeOutCubic),
                  const SizedBox(height: AppSpacing.lg),
                  SpendChartCard(
                    title: 'Total Spend',
                    amountLabel: CurrencyFormat.dollars(30),
                    points: cards.spendSeries,
                    dropdownLabel: cards.spendFilter.label,
                    onDropdownTap: () => _cycleFilter(context, cards),
                  ).animate(delay: 80.ms).fadeIn(duration: 400.ms),
                  const SizedBox(height: AppSpacing.xxl),
                  SectionHeader(
                    title: 'Transaction History',
                    actionLabel: 'See all',
                    onAction: () {},
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  ...dashboard.transactions.take(2).map(
                        (tx) => TransactionTile(transaction: tx),
                      ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _cycleFilter(BuildContext context, CardsProvider cards) {
    const order = [
      TimeFilter.weekly,
      TimeFilter.monthly,
      TimeFilter.today,
      TimeFilter.year,
    ];
    final next = order[(cards.spendFilter.index + 1) % order.length];
    cards.setSpendFilter(next);
  }
}
