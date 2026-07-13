import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/constants/app_assets.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/currency_format.dart';
import '../../data/models/payment_card.dart';
import 'common_widgets.dart';

class MastercardLogo extends StatelessWidget {
  const MastercardLogo({super.key, this.size = 28});

  final double size;

  @override
  Widget build(BuildContext context) {
    final symbolWidth = size * 1.55;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: symbolWidth,
          height: size,
          child: Stack(
            children: [
              Positioned(
                left: 0,
                child: Container(
                  width: size,
                  height: size,
                  decoration: const BoxDecoration(
                    color: AppColors.mastercardRed,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              Positioned(
                right: 0,
                child: Container(
                  width: size,
                  height: size,
                  decoration: BoxDecoration(
                    color: AppColors.mastercardOrange.withValues(alpha: 0.92),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: size * 0.12),
        Text(
          'mastercard',
          style: GoogleFonts.inter(
            fontSize: size * 0.38,
            fontWeight: FontWeight.w500,
            color: AppColors.textPrimary,
            height: 1,
            letterSpacing: -0.2,
          ),
        ),
      ],
    );
  }
}

/// Gold EMV chip from Figma (`chip.svg`).
class EmvChip extends StatelessWidget {
  const EmvChip({super.key, this.height = 34});

  final double height;

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      AppAssets.chip,
      height: height,
      fit: BoxFit.contain,
    );
  }
}

class ContactlessIndicator extends StatelessWidget {
  const ContactlessIndicator({super.key, this.height = 13});

  final double height;

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      AppAssets.contactless,
      height: height,
      fit: BoxFit.contain,
    );
  }
}

class BankCardWidget extends StatelessWidget {
  const BankCardWidget({
    super.key,
    required this.card,
    this.compact = false,
    this.showChip = true,
  });

  final PaymentCard card;
  final bool compact;
  final bool showChip;

  @override
  Widget build(BuildContext context) {
    final chipHeight = compact ? 22.0 : 26.0;
    final contactlessHeight = compact ? 20.0 : 24.0;

    return AnimatedOpacity(
      duration: const Duration(milliseconds: 250),
      opacity: card.isFrozen ? 0.55 : 1,
      child: AspectRatio(
        aspectRatio: 1.586,
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.fromLTRB(
            compact ? 16 : 20,
            compact ? 14 : 16,
            compact ? 16 : 20,
            compact ? 14 : 16,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF1A1A1A), Color(0xFF0E0E0E), Color(0xFF181818)],
            ),
            border: Border.all(color: AppColors.border.withValues(alpha: 0.6)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.35),
                blurRadius: 18,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Stack(
            children: [
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(painter: _NoisePainter()),
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header: chip sits lower-left; Mastercard sits top-right (Figma).
                  SizedBox(
                    height: compact ? 48 : 56,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        if (showChip)
                          Positioned(
                            left: 0,
                            bottom: 0,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                EmvChip(height: chipHeight),
                                const SizedBox(width: 10),
                                ContactlessIndicator(height: contactlessHeight),
                              ],
                            ),
                          ),
                        const Positioned(
                          right: 0,
                          top: 0,
                          child: MastercardLogo(size: 20),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(flex: 2),
                  Text(
                    card.maskedNumber,
                    style: GoogleFonts.inter(
                      fontSize: compact ? 16 : 18,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1.6,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const Spacer(flex: 2),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 5,
                        child: _Meta(
                          label: 'Card Holder',
                          value: card.holderName,
                        ),
                      ),
                      Expanded(
                        flex: 4,
                        child: _Meta(label: 'Valid', value: card.validThru),
                      ),
                      Expanded(
                        flex: 2,
                        child: _Meta(
                          label: 'CVV',
                          value: card.displayCvv,
                          alignEnd: true,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              if (card.isFrozen)
                Positioned(
                  top: 0,
                  left: 0,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.9),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'FROZEN',
                      style: GoogleFonts.inter(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class BalanceCard extends StatelessWidget {
  const BalanceCard({
    super.key,
    required this.balance,
    this.onAddCash,
    this.onSendMoney,
    this.onQr,
  });

  final double balance;
  final VoidCallback? onAddCash;
  final VoidCallback? onSendMoney;
  final VoidCallback? onQr;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1A1A1A), Color(0xFF101010)],
        ),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.55)),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(painter: _NoisePainter()),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Align(
                alignment: Alignment.topRight,
                child: MastercardLogo(size: 24),
              ),
              Text(
                'Total Balance',
                style: GoogleFonts.inter(
                  fontSize: 22,
                  fontWeight: FontWeight.w400,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 320),
                      transitionBuilder: (child, animation) => FadeTransition(
                        opacity: animation,
                        child: SlideTransition(
                          position: Tween<Offset>(
                            begin: const Offset(0, 0.15),
                            end: Offset.zero,
                          ).animate(animation),
                          child: child,
                        ),
                      ),
                      layoutBuilder: (currentChild, previousChildren) {
                        return Stack(
                          alignment: Alignment.centerLeft,
                          children: <Widget>[
                            ...previousChildren,
                            ?currentChild,
                          ],
                        );
                      },
                      child: Text(
                        CurrencyFormat.dollars(balance.round()),
                        key: ValueKey(balance.round()),
                        textAlign: TextAlign.left,
                        style: GoogleFonts.inter(
                          fontSize: 34,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ),
                  CircleIconButton(
                    icon: Icons.qr_code_2_rounded,
                    onTap: onQr,
                    size: 44,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),
              Row(
                children: [
                  Expanded(
                    child: _ActionButton(
                      icon: Icons.add,
                      label: 'Add Cash',
                      onTap: onAddCash,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: _ActionButton(
                      icon: Icons.north_east_rounded,
                      label: 'Send Money',
                      onTap: onSendMoney,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.icon,
    required this.label,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.primary,
      borderRadius: BorderRadius.circular(3),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(3),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 18, color: Colors.white),
              const SizedBox(width: 6),
              Text(
                label,
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Meta extends StatelessWidget {
  const _Meta({
    required this.label,
    required this.value,
    this.alignEnd = false,
  });

  final String label;
  final String value;
  final bool alignEnd;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment:
          alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 11,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: GoogleFonts.inter(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}

class _NoisePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white.withValues(alpha: 0.015);
    const step = 3.0;
    for (double y = 0; y < size.height; y += step) {
      for (double x = 0; x < size.width; x += step) {
        if (((x + y) ~/ step) % 3 == 0) {
          canvas.drawCircle(Offset(x, y), 0.6, paint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
