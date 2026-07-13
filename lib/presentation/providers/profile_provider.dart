import 'package:flutter/foundation.dart';

import '../../data/models/user_profile.dart';
import '../../data/repositories/finance_repository.dart';

class ProfileProvider extends ChangeNotifier {
  ProfileProvider(this._repository);

  final FinanceRepository _repository;

  UserProfile get user => _repository.user;

  Future<void> setNotifications(bool enabled) async {
    await _repository.updateUser(
      user.copyWith(notificationsEnabled: enabled),
    );
    notifyListeners();
  }
}
