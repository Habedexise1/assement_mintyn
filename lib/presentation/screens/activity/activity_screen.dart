import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/currency_format.dart';
import '../../../data/models/dashboard_snapshot.dart';
import '../../../data/repositories/finance_repository.dart';
import '../../providers/dashboard_provider.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/spend_chart_card.dart';
import '../../widgets/transaction_tile.dart';

class ActivityScreen extends StatefulWidget {
  const ActivityScreen({super.key});

  @override
  State<ActivityScreen> createState() => _ActivityScreenState();
}

class _ActivityScreenState extends State<ActivityScreen> {
  TimeFilter _filter = TimeFilter.weekly;

  @override
  Widget build(BuildContext context) {
    final dashboard = context.watch<DashboardProvider>();
    final repo = context.read<FinanceRepository>();
    final points = repo.spendSeries(_filter);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            AppScaffoldHeader(
              title: 'My Activity',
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
                  SpendChartCard(
                    title: 'Total Spending',
                    amountLabel: CurrencyFormat.dollars(
                      dashboard.balance.round(),
                    ),
                    points: points,
                    centeredHeader: true,
                    filters: const ['Weekly', 'Monthly', 'Today', 'Year'],
                    selectedFilterIndex: _filter.index,
                    onFilterSelected: (i) {
                      setState(() => _filter = TimeFilter.values[i]);
                    },
                  ).animate().fadeIn(duration: 400.ms),
                  const SizedBox(height: AppSpacing.lg),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Recent Transfer',
                          style: GoogleFonts.inter(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: SizedBox(
                                height: 48,
                                child: Stack(
                                  children: [
                                    for (var i = 0;
                                        i < repo.recentTransferAvatars.length;
                                        i++)
                                      Positioned(
                                        left: i * 32.0,
                                        child: CircleAvatar(
                                          radius: 22,
                                          backgroundColor:
                                              AppColors.surfaceMuted,
                                          backgroundImage: NetworkImage(
                                            repo.recentTransferAvatars[i],
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                            Material(
                              color: AppColors.primary,
                              shape: const CircleBorder(),
                              child: InkWell(
                                customBorder: const CircleBorder(),
                                onTap: () {},
                                child: const SizedBox(
                                  width: 44,
                                  height: 44,
                                  child: Icon(Icons.add, color: Colors.white),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ).animate(delay: 80.ms).fadeIn(duration: 350.ms),
                  const SizedBox(height: AppSpacing.xxl),
                  SectionHeader(
                    title: 'Transaction History',
                    actionLabel: 'See all',
                    onAction: () {},
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  if (dashboard.transactions.isNotEmpty)
                    TransactionTile(
                      transaction: dashboard.transactions.firstWhere(
                        (t) => !t.isCredit,
                        orElse: () => dashboard.transactions.first,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
