import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../../providers/auth_provider.dart';
import '../../providers/locale_provider.dart';
import '../../providers/notification_provider.dart';
import '../../widgets/custom_button.dart';
import '../../utils/app_colors.dart';
import 'booking_history_screen.dart';
import '../wallet_screen.dart';
import 'saved_technicians_screen.dart';

class CustomerProfileScreen extends StatelessWidget {
  const CustomerProfileScreen({super.key});

  Future<void> _logout(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Logout')),
        ],
      ),
    );
    if (confirmed == true) {
      // ignore: use_build_context_synchronously
      Provider.of<NotificationProvider>(context, listen: false).stopListening();
      // ignore: use_build_context_synchronously
      Provider.of<AuthProvider>(context, listen: false).logout();
      if (context.mounted) {
        Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Consumer<AuthProvider>(
      builder: (context, auth, _) {
        final name = auth.userName ?? 'User';
        final email = auth.userEmail ?? 'user@example.com';
        final isTechnician = auth.currentUser?.role == 'technician';
        final status = auth.currentUser?.status ?? '';

        return Scaffold(
          appBar: AppBar(title: Text(l10n?.profile ?? 'Profile')),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                const SizedBox(height: 20),
                CircleAvatar(
                  radius: 50,
                  backgroundColor: AppColors.primaryBlue.withOpacity(0.1),
                  child: const Icon(Icons.person, size: 50, color: AppColors.primaryBlue),
                ),
                const SizedBox(height: 16),
                Text(name, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(email, style: const TextStyle(color: Colors.grey)),
                if (isTechnician) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: status == 'active' 
                          ? Colors.green.withOpacity(0.1) 
                          : (status == 'rejected' ? Colors.red.withOpacity(0.1) : Colors.orange.withOpacity(0.1)),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: status == 'active' 
                            ? Colors.green 
                            : (status == 'rejected' ? Colors.red : Colors.orange),
                        width: 1,
                      ),
                    ),
                    child: Text(
                      status == 'active' 
                          ? 'Verified Technician' 
                          : (status == 'rejected' ? 'Verification Rejected' : 'Pending Verification'),
                      style: TextStyle(
                        color: status == 'active' 
                            ? Colors.green.shade800 
                            : (status == 'rejected' ? Colors.red.shade800 : Colors.orange.shade800),
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 30),
                Card(
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.history),
                        title: const Text('Booking History'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const BookingHistoryScreen()),
                          );
                        },
                      ),
                      const Divider(),
                      ListTile(
                        leading: const Icon(Icons.favorite_border),
                        title: const Text('Saved Technicians'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const SavedTechniciansScreen()),
                          );
                        },
                      ),
                      const Divider(),
                      ListTile(
                        leading: const Icon(Icons.account_balance_wallet_outlined),
                        title: Text(l10n?.wallet ?? 'Wallet'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const WalletScreen()),
                          );
                        },
                      ),
                      const Divider(),
                      Consumer<LocaleProvider>(
                        builder: (context, localeProvider, _) {
                          final isSwahili = localeProvider.locale.languageCode == 'sw';
                          return ListTile(
                            leading: const Icon(Icons.language),
                            title: const Text('Language (Lugha)'),
                            subtitle: Text(isSwahili ? 'Swahili' : 'English'),
                            trailing: Switch(
                              value: isSwahili,
                              activeColor: AppColors.primaryBlue,
                              onChanged: (value) {
                                localeProvider.setLocale(Locale(value ? 'sw' : 'en'));
                              },
                            ),
                          );
                        },
                      ),
                      const Divider(),
                      ListTile(
                        leading: const Icon(Icons.help_outline),
                        title: const Text('Help & Support'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () {},
                      ),
                      if (isTechnician && status == 'active') ...[
                        const Divider(),
                        ListTile(
                          leading: const Icon(Icons.dashboard_outlined, color: AppColors.primaryBlue),
                          title: const Text('Technician Dashboard', style: TextStyle(color: AppColors.primaryBlue, fontWeight: FontWeight.bold)),
                          trailing: const Icon(Icons.chevron_right, color: AppColors.primaryBlue),
                          onTap: () {
                            Navigator.pushReplacementNamed(context, '/technician');
                          },
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                CustomButton(
                  text: 'Logout',
                  onPressed: () => _logout(context),
                  isOutlined: true,
                  icon: Icons.logout,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
