import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/currency_format.dart';
import '../../data/models/transaction.dart';

class TransactionTile extends StatelessWidget {
  const TransactionTile({super.key, required this.transaction});

  final Transaction transaction;

  @override
  Widget build(BuildContext context) {
    final signed = transaction.isCredit
        ? transaction.amount
        : -transaction.amount;
    final color =
        transaction.isCredit ? AppColors.credit : AppColors.debit;
    final time = DateFormat('h:mm a').format(transaction.timestamp).toLowerCase();
    final date = DateFormat('dd-MM-yyyy').format(transaction.timestamp);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.surface,
              border: Border.all(color: AppColors.border),
            ),
            child: Icon(
              _iconFor(transaction.category),
              color: AppColors.textPrimary,
              size: 22,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  transaction.title,
                  style: GoogleFonts.inter(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '$time · $date',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Text(
            CurrencyFormat.amount(signed, showSign: true),
            style: GoogleFonts.inter(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  IconData _iconFor(TransactionCategory category) {
    switch (category) {
      case TransactionCategory.eWallet:
        return Icons.account_balance_wallet_outlined;
      case TransactionCategory.onlineShopping:
        return Icons.shopping_bag_outlined;
      case TransactionCategory.bankingFee:
        return Icons.account_balance_outlined;
      case TransactionCategory.saving:
        return Icons.savings_outlined;
      case TransactionCategory.transfer:
        return Icons.public_outlined;
    }
  }
}
