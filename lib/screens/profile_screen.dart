import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../config/app_theme.dart';
import '../providers/auth_provider.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      body: SafeArea(
        child: Consumer<AuthProvider>(
          builder: (_, auth, __) {
            final user = auth.user;
            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  const SizedBox(height: 16),
                  // Avatar
                  Container(
                    width: 90, height: 90,
                    decoration: BoxDecoration(gradient: AppColors.primaryGradient, shape: BoxShape.circle),
                    child: Center(
                      child: Text(
                        (user?.name ?? 'U')[0].toUpperCase(),
                        style: GoogleFonts.outfit(fontSize: 36, fontWeight: FontWeight.w700, color: Colors.white),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(user?.name ?? 'User', style: GoogleFonts.outfit(fontSize: 22, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                  Text(user?.email ?? '', style: GoogleFonts.inter(fontSize: 14, color: AppColors.textSecondary)),
                  const SizedBox(height: 28),

                  // Menu items
                  _menuItem(context, Icons.person_outline, 'Edit Profile', () => Navigator.pushNamed(context, '/edit-profile')),
                  _menuItem(context, Icons.location_on_outlined, 'My Addresses', () => Navigator.pushNamed(context, '/addresses')),
                  _menuItem(context, Icons.receipt_long_outlined, 'My Orders', () => Navigator.pushNamed(context, '/orders')),
                  _menuItem(context, Icons.favorite_outline, 'Wishlist', () {}),
                  
                  // Admin panel
                  if (user?.isAdmin == true) ...[
                    const SizedBox(height: 8),
                    Container(
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      decoration: BoxDecoration(
                        gradient: AppColors.primaryGradient,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: ListTile(
                        leading: const Icon(Icons.admin_panel_settings, color: Colors.white),
                        title: const Text('Admin Panel', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                        trailing: const Icon(Icons.arrow_forward_ios, color: Colors.white70, size: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        onTap: () => Navigator.pushNamed(context, '/admin'),
                      ),
                    ),
                  ],

                  const SizedBox(height: 8),
                  _menuItem(context, Icons.help_outline, 'Help & Support', () {}),
                  _menuItem(context, Icons.info_outline, 'About', () {}),
                  const SizedBox(height: 8),

                  // Logout
                  Container(
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    child: ListTile(
                      leading: const Icon(Icons.logout_rounded, color: AppColors.error),
                      title: const Text('Logout', style: TextStyle(color: AppColors.error, fontWeight: FontWeight.w500)),
                      tileColor: AppColors.error.withValues(alpha: 0.08),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      onTap: () => _showLogoutDialog(context, auth),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text('ShopVault v1.0.0', style: TextStyle(color: AppColors.textHint, fontSize: 12)),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _menuItem(BuildContext context, IconData icon, String title, VoidCallback onTap) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: ListTile(
        leading: Icon(icon, color: AppColors.textPrimary, size: 22),
        title: Text(title, style: const TextStyle(color: AppColors.textPrimary, fontSize: 15)),
        trailing: const Icon(Icons.arrow_forward_ios, color: AppColors.textHint, size: 16),
        tileColor: AppColors.bgCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        onTap: onTap,
      ),
    );
  }

  void _showLogoutDialog(BuildContext context, AuthProvider auth) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.bgSecondary,
        title: const Text('Logout?', style: TextStyle(color: AppColors.textPrimary)),
        content: const Text('Are you sure you want to logout?', style: TextStyle(color: AppColors.textSecondary)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              auth.logout();
              Navigator.pushNamedAndRemoveUntil(context, '/login', (_) => false);
            },
            child: const Text('Logout', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
  }
}
