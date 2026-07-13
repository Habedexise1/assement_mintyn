import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/theme/app_colors.dart';
import '../../providers/cards_provider.dart';
import '../../widgets/bank_card_widgets.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/quick_actions.dart';
import '../../widgets/settings_tile.dart';
import 'card_transaction_screen.dart';

class CardsScreen extends StatefulWidget {
  const CardsScreen({super.key});

  @override
  State<CardsScreen> createState() => _CardsScreenState();
}

class _CardsScreenState extends State<CardsScreen> {
  late final PageController _pageController;

  @override
  void initState() {
    super.initState();
    final initial = context.read<CardsProvider>().selectedIndex;
    _pageController = PageController(
      viewportFraction: 0.88,
      initialPage: initial,
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CardsProvider>();
    final cards = provider.cards;
    final selected = provider.selectedCard;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            AppScaffoldHeader(
              title: 'Your Card',
              subtitle:
                  '${provider.physicalCount} Physical Card, ${provider.virtualCount} Virtual Card',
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
                padding: const EdgeInsets.only(bottom: 28),
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.screen,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: _TypeTab(
                            label: 'Physical Card',
                            selected: provider.tab == CardTypeTab.physical,
                            onTap: () {
                              provider.setTab(CardTypeTab.physical);
                              _jumpTo(0);
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _TypeTab(
                            label: 'Virtual Card',
                            selected: provider.tab == CardTypeTab.virtual,
                            onTap: () {
                              provider.setTab(CardTypeTab.virtual);
                              _jumpTo(0);
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  SizedBox(
                    height: 210,
                    child: cards.isEmpty
                        ? Center(
                            child: Text(
                              'No cards in this category',
                              style: GoogleFonts.inter(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          )
                        : PageView.builder(
                            controller: _pageController,
                            itemCount: cards.length,
                            onPageChanged: provider.setSelectedIndex,
                            itemBuilder: (context, index) {
                              return AnimatedBuilder(
                                animation: _pageController,
                                builder: (context, child) {
                                  var scale = 1.0;
                                  if (_pageController.position.haveDimensions) {
                                    final page = _pageController.page ??
                                        provider.selectedIndex.toDouble();
                                    scale = (1 - (page - index).abs() * 0.08)
                                        .clamp(0.9, 1.0);
                                  }
                                  return Transform.scale(
                                    scale: scale,
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 6,
                                      ),
                                      child: child,
                                    ),
                                  );
                                },
                                child: Align(
                                  alignment: Alignment.center,
                                  child: BankCardWidget(card: cards[index]),
                                ),
                              );
                            },
                          ),
                  )
                      .animate()
                      .fadeIn(duration: 350.ms)
                      .slideY(begin: 0.06, curve: Curves.easeOutCubic),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (var i = 0; i < cards.length; i++)
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          margin: const EdgeInsets.symmetric(horizontal: 3),
                          width: i == provider.selectedIndex ? 18 : 7,
                          height: 7,
                          decoration: BoxDecoration(
                            color: i == provider.selectedIndex
                                ? AppColors.primary
                                : AppColors.border,
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      CardActionButton(
                        icon: Icons.ac_unit_rounded,
                        label: 'Freeze Card',
                        active: selected?.isFrozen ?? false,
                        onTap: provider.toggleFrozen,
                      ),
                      CardActionButton(
                        icon: selected?.revealDetails == true
                            ? Icons.visibility_rounded
                            : Icons.visibility_off_outlined,
                        label: 'Reveal',
                        active: selected?.revealDetails ?? false,
                        onTap: provider.toggleReveal,
                      ),
                      CardActionButton(
                        icon: Icons.ac_unit_rounded,
                        label: 'Freeze Card',
                        active: selected?.isFrozen ?? false,
                        onTap: provider.toggleFrozen,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.screen,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Card Settings',
                          style: GoogleFonts.inter(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 12),
                        SettingsTile(
                          svgAsset: AppAssets.changePin,
                          svgSize: 24,
                          tintSvg: true,
                          label: 'Change Pin',
                          trailing: Switch(
                            value: selected?.changePin ?? false,
                            onChanged: (v) =>
                                provider.updateSetting(changePin: v),
                          ),
                        ),
                        SettingsTile(
                          svgAsset: AppAssets.qrPayment,
                          svgSize: 24,
                          tintSvg: true,
                          label: 'QR Payment',
                          trailing: Switch(
                            value: selected?.qrPayment ?? false,
                            onChanged: (v) =>
                                provider.updateSetting(qrPayment: v),
                          ),
                        ),
                        SettingsTile(
                          svgAsset: AppAssets.onlineShopping,
                          svgSize: 24,
                          tintSvg: true,
                          label: 'Online Shopping',
                          trailing: Switch(
                            value: selected?.onlineShopping ?? false,
                            onChanged: (v) =>
                                provider.updateSetting(onlineShopping: v),
                          ),
                        ),
                        SettingsTile(
                          svgAsset: AppAssets.cardTransactions,
                          svgSize: 24,
                          tintSvg: true,
                          label: 'Card Transactions',
                          onTap: () {
                            Navigator.of(context).push(
                              PageRouteBuilder(
                                pageBuilder:
                                    (context, animation, secondaryAnimation) =>
                                        const CardTransactionScreen(),
                                transitionsBuilder: (
                                  context,
                                  animation,
                                  secondaryAnimation,
                                  child,
                                ) {
                                  return FadeTransition(
                                    opacity: animation,
                                    child: SlideTransition(
                                      position: Tween<Offset>(
                                        begin: const Offset(0.05, 0),
                                        end: Offset.zero,
                                      ).animate(animation),
                                      child: child,
                                    ),
                                  );
                                },
                              ),
                            );
                          },
                        ),
                        SettingsTile(
                          svgAsset: AppAssets.tapPay,
                          svgSize: 24,
                          tintSvg: true,
                          label: 'Tap Pay',
                          trailing: Switch(
                            value: selected?.tapPay ?? false,
                            onChanged: (v) =>
                                provider.updateSetting(tapPay: v),
                          ),
                        ),
                        if (provider.error != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(
                              provider.error!,
                              style: GoogleFonts.inter(
                                color: AppColors.debit,
                                fontSize: 12,
                              ),
                            ),
                          ),
                      ],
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

  void _jumpTo(int index) {
    if (!_pageController.hasClients) return;
    _pageController.jumpToPage(index);
  }
}

class _TypeTab extends StatelessWidget {
  const _TypeTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.surfaceMuted,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: selected ? AppColors.primary : Colors.transparent,
            width: 1.3,
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: selected ? AppColors.textPrimary : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}
