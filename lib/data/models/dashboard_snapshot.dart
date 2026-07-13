class SpendPoint {
  const SpendPoint({required this.label, required this.value});

  final String label;
  final double value;
}

class DashboardSnapshot {
  const DashboardSnapshot({
    required this.totalBalance,
    required this.transactions,
    required this.spendSeries,
    required this.totalSpend,
    required this.recentTransferAvatars,
  });

  final double totalBalance;
  final List<dynamic> transactions;
  final List<SpendPoint> spendSeries;
  final double totalSpend;
  final List<String> recentTransferAvatars;
}

enum TimeFilter { weekly, monthly, today, year }

extension TimeFilterLabel on TimeFilter {
  String get label {
    switch (this) {
      case TimeFilter.weekly:
        return 'Weekly';
      case TimeFilter.monthly:
        return 'Monthly';
      case TimeFilter.today:
        return 'Today';
      case TimeFilter.year:
        return 'Year';
    }
  }
}
