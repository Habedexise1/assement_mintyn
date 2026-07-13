import '../models/dashboard_snapshot.dart';
import '../models/payment_card.dart';
import '../models/transaction.dart';
import '../models/user_profile.dart';
import '../services/mock_api_service.dart';

class FinanceRepository {
  FinanceRepository(this._api);

  final MockApiService _api;

  Stream<double> get balanceStream => _api.balanceStream;
  Stream<List<Transaction>> get transactionsStream => _api.transactionsStream;
  Stream<bool> get connectionStream => _api.connectionStream;

  bool get isConnected => _api.isConnected;
  double get currentBalance => _api.currentBalance;
  UserProfile get user => _api.user;
  List<PaymentCard> get cards => _api.cards;
  List<String> get recentTransferAvatars => _api.recentTransferAvatars;

  Future<void> connect() => _api.connect();

  Future<List<Transaction>> fetchTransactions(TimeFilter filter) =>
      _api.fetchTransactions(filter: filter);

  List<SpendPoint> spendSeries(TimeFilter filter) =>
      _api.spendSeriesFor(filter);

  Future<PaymentCard> updateCard(PaymentCard card) => _api.updateCard(card);

  Future<UserProfile> updateUser(UserProfile user) => _api.updateUser(user);

  Future<void> dispose() => _api.dispose();
}
