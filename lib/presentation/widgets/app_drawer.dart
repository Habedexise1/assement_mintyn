import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_assets.dart';
import '../../core/theme/app_colors.dart';
import '../providers/profile_provider.dart';
import '../screens/activity/activity_screen.dart';
import '../screens/cards/cards_screen.dart';
import 'settings_tile.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<ProfileProvider>().user;
    final width = MediaQuery.sizeOf(context).width * 0.82;

    return Drawer(
      backgroundColor: AppColors.background,
      width: width.clamp(280, 340),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                children: [
                  CircleAvatar(
                    radius: 36,
                    backgroundColor: AppColors.surfaceMuted,
                    backgroundImage: NetworkImage(profile.avatarUrl),
                  ),
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: Container(
                      width: 26,
                      height: 26,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.25),
                            blurRadius: 4,
                            offset: const Offset(0, 1),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.edit,
                        size: 14,
                        color: AppColors.editAccent,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                'Welcome',
                style: GoogleFonts.inter(
                  fontSize: 13,
                  color: AppColors.textPrimary,
                ),
              ),
              Text(
                profile.name,
                style: GoogleFonts.inter(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 18),
              const Divider(
                height: 1,
                thickness: 1,
                color: AppColors.divider,
              ),
              const SizedBox(height: 18),
              Text(
                'Profile Settings',
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 10),
              SettingsTile(
                svgAsset: AppAssets.eStatement,
                label: 'E-Statement',
                onTap: () => Navigator.pop(context),
              ),
              SettingsTile(
                svgAsset: AppAssets.creditCard,
                label: 'Credit Card',
                onTap: () {
                  Navigator.pop(context);
                  Navigator.of(context).push(
                    _fadeRoute(const CardsScreen()),
                  );
                },
              ),
              SettingsTile(
                icon: Icons.bar_chart_rounded,
                label: 'My Activity',
                onTap: () {
                  Navigator.pop(context);
                  Navigator.of(context).push(
                    _fadeRoute(const ActivityScreen()),
                  );
                },
              ),
              SettingsTile(
                svgAsset: AppAssets.settings,
                label: 'Settings',
                onTap: () => Navigator.pop(context),
              ),
              const SizedBox(height: 8),
              Text(
                'Notification',
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              SettingsTile(
                svgAsset: AppAssets.appNotification,
                label: 'App Notification',
                trailing: Switch(
                  value: profile.notificationsEnabled,
                  onChanged: (v) =>
                      context.read<ProfileProvider>().setNotifications(v),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'More',
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              SettingsTile(
                svgAsset: AppAssets.language,
                label: 'Language',
                onTap: () => Navigator.pop(context),
              ),
              SettingsTile(
                svgAsset: AppAssets.country,
                label: 'Country',
                onTap: () => Navigator.pop(context),
              ),
              const Spacer(),
              LogoutButton(
                onTap: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Logged out (demo)')),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

PageRoute<T> _fadeRoute<T>(Widget page) {
  return PageRouteBuilder<T>(
    pageBuilder: (context, animation, secondaryAnimation) => page,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      return FadeTransition(
        opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0.04, 0),
            end: Offset.zero,
          ).animate(
            CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
          ),
          child: child,
        ),
      );
    },
    transitionDuration: const Duration(milliseconds: 320),
  );
}
