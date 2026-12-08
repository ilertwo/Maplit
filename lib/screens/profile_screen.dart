import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/widgets/app_widgets.dart';
import '../core/widgets/bottom_navigation_bar.dart';
import '../data/storage/settings_storage.dart';
import '../models/loan_item.dart';
import '../providers/auth_provider.dart';
import '../providers/loan_provider.dart';
import 'edit_profile_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  static const _languages = ['English', 'Українська'];

  Future<void> _signOut() async {
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    await context.read<AuthProvider>().signOut();
    messenger.showSnackBar(const SnackBar(content: Text('Signed out')));
    navigator.popUntil((r) => r.isFirst); // корінь стане LoginScreen
  }

  Future<void> _chooseLanguage() async {
    final storage = context.read<SettingsStorage>();
    final chosen = await showDialog<String>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: const Text('Language'),
        children: [
          for (final lang in _languages)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(ctx, lang),
              child: Row(
                children: [
                  Expanded(child: Text(lang)),
                  if (lang == storage.language)
                    const Icon(Icons.check, color: Color(0xFF6B4FA0)),
                ],
              ),
            ),
        ],
      ),
    );
    if (chosen == null) return;
    await storage.setLanguage(chosen);
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final loans = context.watch<LoanProvider>();
    final storage = context.read<SettingsStorage>();
    final photo = auth.photoUrl;

    return Scaffold(
      backgroundColor: const Color(0xFFFAF8FC),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFAF8FC),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.settings_outlined, color: Colors.black87),
          onPressed: () {},
        ),
        title: const Text(
          'Profile',
          style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined, color: Colors.black87),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                settings: const RouteSettings(name: 'edit_profile'),
                builder: (_) => const EditProfileScreen(),
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Column(
          children: [
            const SizedBox(height: 12),
            CircleAvatar(
              radius: 48,
              backgroundColor: const Color(0xFFEFE7F8),
              backgroundImage: (photo != null && photo.isNotEmpty)
                  ? NetworkImage(photo) as ImageProvider
                  : const AssetImage('assets/images/5.png'),
              onBackgroundImageError: (_, __) {},
            ),
            const SizedBox(height: 16),
            Text(
              auth.displayName,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E1E1E),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              auth.email,
              style: const TextStyle(fontSize: 13, color: Color(0xFF7A7A7A)),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: _StatCard(
                    value: loans.count(LoanType.borrowed).toString(),
                    label: 'Return',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _StatCard(
                    value: loans.count(LoanType.lent).toString(),
                    label: 'Pick up',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            ProfileMenuItem(
              icon: Icons.settings_outlined,
              title: 'Settings',
              onTap: () {},
            ),
            const SizedBox(height: 12),
            ProfileMenuItem(
              icon: Icons.translate,
              title: 'Language',
              trailing: storage.language,
              onTap: _chooseLanguage,
            ),
            const SizedBox(height: 12),
            ProfileMenuItem(
              icon: Icons.logout,
              title: 'Sign Out',
              isDestructive: true,
              onTap: _signOut,
            ),
            const SizedBox(height: 40),
            const Text(
              'Borrowed Items Manager · v1.0',
              style: TextStyle(fontSize: 12, color: Color(0xFF9E9E9E)),
            ),
          ],
        ),
      ),
      bottomNavigationBar: CustomBottomNavBar(
        selectedIndex: 1,
        onHomeTap: () => Navigator.pop(context), // Home уже під цим екраном
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String value;
  final String label;
  const _StatCard({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        color: const Color(0xFFF0EBF4),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1E1E1E),
            ),
          ),
          const SizedBox(height: 4),
          Text(label,
              style: const TextStyle(fontSize: 12, color: Color(0xFF7A7A7A))),
        ],
      ),
    );
  }
}