import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/models/dashboard_snapshot.dart';
import '../../providers/dashboard_provider.dart';
import '../../widgets/app_drawer.dart';
import '../../widgets/bank_card_widgets.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/quick_actions.dart';
import '../../widgets/transaction_tile.dart';
import '../cards/cards_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DashboardProvider>();

    return Scaffold(
      key: _scaffoldKey,
      drawer: const AppDrawer(),
      body: SafeArea(
        child: switch (provider.state) {
          LoadState.loading || LoadState.idle => const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            ),
          LoadState.error => _ErrorView(
              message: provider.error ?? 'Something went wrong',
              onRetry: provider.retry,
            ),
          LoadState.ready => Column(
              children: [
                ConnectionBanner(connected: provider.isConnected),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.screen - 8,
                    AppSpacing.sm,
                    AppSpacing.screen,
                    AppSpacing.md,
                  ),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () =>
                            _scaffoldKey.currentState?.openDrawer(),
                        icon: const Icon(Icons.menu_rounded, size: 26),
                      ),
                      Expanded(
                        child: Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(
                                text: 'Welcome ',
                                style: GoogleFonts.inter(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              TextSpan(
                                text: provider.userName,
                                style: GoogleFonts.inter(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      CircleIconButton(
                        icon: Icons.notifications_none_rounded,
                        bordered: true,
                        onTap: () {},
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: RefreshIndicator(
                    color: AppColors.primary,
                    backgroundColor: AppColors.surface,
                    onRefresh: provider.retry,
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(
                        parent: BouncingScrollPhysics(),
                      ),
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.screen,
                        0,
                        AppSpacing.screen,
                        28,
                      ),
                      children: [
                        BalanceCard(
                          balance: provider.balance,
                          onAddCash: () => _snack(context, 'Add Cash'),
                          onSendMoney: () => _snack(context, 'Send Money'),
                          onQr: () => _snack(context, 'QR Payment'),
                        )
                            .animate()
                            .fadeIn(duration: 400.ms)
                            .slideY(begin: 0.08, curve: Curves.easeOutCubic),
                        const SizedBox(height: AppSpacing.lg),
                        QuickActionsBar(
                          onMore: () {
                            Navigator.of(context).push(
                              PageRouteBuilder(
                                pageBuilder:
                                    (context, animation, secondaryAnimation) =>
                                        const CardsScreen(),
                                transitionsBuilder: (
                                  context,
                                  animation,
                                  secondaryAnimation,
                                  child,
                                ) =>
                                    FadeTransition(
                                  opacity: animation,
                                  child: child,
                                ),
                              ),
                            );
                          },
                        )
                            .animate(delay: 80.ms)
                            .fadeIn(duration: 400.ms)
                            .slideY(begin: 0.08, curve: Curves.easeOutCubic),
                        const SizedBox(height: AppSpacing.xxl),
                        SectionHeader(
                          title: 'Transaction History',
                          actionLabel: 'See all',
                          onAction: () => _snack(context, 'See all'),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        FilterChipRow(
                          labels: const ['Weekly', 'Monthly', 'Today'],
                          selectedIndex: provider.filter.index.clamp(0, 2),
                          onSelected: (i) {
                            final filters = [
                              TimeFilter.weekly,
                              TimeFilter.monthly,
                              TimeFilter.today,
                            ];
                            provider.setFilter(filters[i]);
                          },
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        ...provider.transactions.map(
                          (tx) => TransactionTile(transaction: tx)
                              .animate()
                              .fadeIn(duration: 280.ms)
                              .slideX(begin: 0.03, curve: Curves.easeOut),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
        },
      ),
    );
  }

  void _snack(BuildContext context, String label) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$label tapped')),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.wifi_off_rounded, size: 48, color: AppColors.debit),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton(onPressed: onRetry, child: const Text('Retry')),
          ],
        ),
      ),
    );
  }
}
