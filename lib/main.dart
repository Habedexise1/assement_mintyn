import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'core/theme/app_theme.dart';
import 'data/repositories/finance_repository.dart';
import 'data/services/mock_api_service.dart';
import 'presentation/providers/cards_provider.dart';
import 'presentation/providers/dashboard_provider.dart';
import 'presentation/providers/profile_provider.dart';
import 'presentation/screens/dashboard/dashboard_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.light);
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  final api = MockApiService();
  final repository = FinanceRepository(api);

  runApp(FintechApp(repository: repository));
}

class FintechApp extends StatefulWidget {
  const FintechApp({super.key, required this.repository});

  final FinanceRepository repository;

  @override
  State<FintechApp> createState() => _FintechAppState();
}

class _FintechAppState extends State<FintechApp> {
  late final DashboardProvider _dashboard =
      DashboardProvider(widget.repository)..initialize();
  late final CardsProvider _cards = CardsProvider(widget.repository);
  late final ProfileProvider _profile = ProfileProvider(widget.repository);

  @override
  void dispose() {
    _dashboard.dispose();
    _cards.dispose();
    _profile.dispose();
    widget.repository.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<FinanceRepository>.value(value: widget.repository),
        ChangeNotifierProvider<DashboardProvider>.value(value: _dashboard),
        ChangeNotifierProvider<CardsProvider>.value(value: _cards),
        ChangeNotifierProvider<ProfileProvider>.value(value: _profile),
      ],
      child: MaterialApp(
        title: 'Fintech Dark UI',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.dark,
        home: const DashboardScreen(),
      ),
    );
  }
}
