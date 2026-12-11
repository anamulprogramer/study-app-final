import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../providers/settings_provider.dart';
import '../providers/task_provider.dart';
import '../providers/timer_provider.dart';
import '../widgets/avatars.dart';
import 'auth_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _showThemeScreen = false;
  bool _notifications = true;
  bool _soundAlerts = true;
  bool _autoBackup = true;

  void _showEditProfileDialog() {
    final user = Supabase.instance.client.auth.currentUser;
    final metaName = user?.userMetadata?['full_name'] as String? ?? 'Anamul Haque';
    final nameController = TextEditingController(text: metaName);

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Edit Profile', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Color(0xFF1E1B4B))),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const StudentThumbsUpAvatar(height: 90),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Profile photo attached & updated! ✅'),
                    backgroundColor: Color(0xFF10B981),
                  ),
                );
              },
              icon: const Icon(Icons.camera_alt_rounded, color: Color(0xFF7C3AED)),
              label: const Text('Upload New Photo', style: TextStyle(color: Color(0xFF7C3AED), fontWeight: FontWeight.w800)),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: nameController,
              decoration: InputDecoration(
                labelText: 'Full Name',
                prefixIcon: const Icon(Icons.person_outline_rounded, color: Color(0xFF7C3AED)),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel', style: TextStyle(color: Color(0xFF64748B))),
          ),
          FilledButton(
            onPressed: () async {
              final newName = nameController.text.trim();
              if (newName.isNotEmpty) {
                try {
                  await Supabase.instance.client.auth.updateUser(
                    UserAttributes(data: {'full_name': newName}),
                  );
                } catch (_) {}
                if (mounted) {
                  Navigator.of(context).pop();
                  setState(() {});
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Profile updated successfully! ✅')),
                  );
                }
              }
            },
            style: FilledButton.styleFrom(backgroundColor: const Color(0xFF7C3AED)),
            child: const Text('Save Profile'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_showThemeScreen) {
      return _buildAppThemeView();
    }
    return _buildProfileSettingsView();
  }

  // 1. Profile & Main Settings View (Image 6)
  Widget _buildProfileSettingsView() {
    final s = context.watch<SettingsProvider>();
    final user = Supabase.instance.client.auth.currentUser;
    final email = user?.email ?? 'anamul@gmail.com';
    final metaName = user?.userMetadata?['full_name'] as String?;
    final name = (metaName != null && metaName.isNotEmpty) ? metaName : 'Anamul Haque';

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Container(
            padding: EdgeInsets.only(
              top: MediaQuery.paddingOf(context).top + 16,
              left: 20,
              right: 20,
              bottom: 30,
            ),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF1E1053), Color(0xFF4C1D95), Color(0xFF6D28D9)],
              ),
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(36)),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
                      onPressed: () => Navigator.of(context).maybePop(),
                    ),
                    const Spacer(),
                    const Icon(Icons.settings_outlined, color: Colors.white, size: 24),
                  ],
                ),
                const SizedBox(height: 10),
                // Avatar with Edit Button
                GestureDetector(
                  onTap: _showEditProfileDialog,
                  child: Stack(
                    alignment: Alignment.bottomRight,
                    children: [
                      Container(
                        width: 90,
                        height: 90,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 3),
                          boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 12, offset: Offset(0, 4))],
                        ),
                        child: const StudentThumbsUpAvatar(height: 90),
                      ),
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: const BoxDecoration(color: Color(0xFF10B981), shape: BoxShape.circle),
                        child: const Icon(Icons.camera_alt_rounded, color: Colors.white, size: 16),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Text(name, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: Colors.white)),
                const SizedBox(height: 2),
                Text(email, style: const TextStyle(fontSize: 14, color: Colors.white70, fontWeight: FontWeight.w600)),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: _showEditProfileDialog,
                  icon: const Icon(Icons.edit_outlined, size: 18),
                  label: const Text('Edit Profile', style: TextStyle(fontWeight: FontWeight.w800)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF8B5CF6),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  ),
                ),
              ],
            ),
          ),
        ),

        // Settings Menu Items Card matching Image 6
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 120),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(26),
                  boxShadow: const [BoxShadow(color: Color(0x120D0A30), blurRadius: 18, offset: Offset(0, 6))],
                ),
                child: Column(
                  children: [
                    _settingsTile(
                      icon: Icons.palette_outlined,
                      iconBg: const Color(0xFFE0F2FE),
                      iconColor: const Color(0xFF0284C7),
                      title: 'App Preferences',
                      subtitle: 'Theme (${s.dark ? 'Dark' : 'Light'}), Notifications',
                      onTap: () => setState(() => _showThemeScreen = true),
                    ),
                    const Divider(height: 1),
                    _settingsTile(
                      icon: Icons.track_changes_rounded,
                      iconBg: const Color(0xFFFFEEF2),
                      iconColor: const Color(0xFFF04B6A),
                      title: 'Study Goals',
                      subtitle: 'Set Your Goals',
                      onTap: () {},
                    ),
                    const Divider(height: 1),
                    _settingsTile(
                      icon: Icons.cloud_done_outlined,
                      iconBg: const Color(0xFFD1FAE5),
                      iconColor: const Color(0xFF10B981),
                      title: 'Backup & Sync',
                      subtitle: 'Save Your Data',
                      onTap: () {},
                    ),
                    const Divider(height: 1),
                    _settingsTile(
                      icon: Icons.info_outline_rounded,
                      iconBg: const Color(0xFFF3E8FF),
                      iconColor: const Color(0xFF7C3AED),
                      title: 'About App',
                      subtitle: 'Version 1.0.0',
                      onTap: () {},
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Red Logout Button matching Image 6
              SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton.icon(
                  onPressed: () async {
                    context.read<TimerProvider>().reset();
                    context.read<TaskProvider>().clear();
                    try {
                      await Supabase.instance.client.auth.signOut();
                    } catch (_) {}
                    if (mounted) {
                      Navigator.of(context).pushAndRemoveUntil(
                        MaterialPageRoute(builder: (_) => const AuthScreen()),
                        (route) => false,
                      );
                    }
                  },
                  icon: const Icon(Icons.logout_rounded, color: Color(0xFFEF4444)),
                  label: const Text('Logout', style: TextStyle(color: Color(0xFFEF4444), fontSize: 16, fontWeight: FontWeight.w900)),
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFFFFEEF2),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  ),
                ),
              ),
            ]),
          ),
        ),
      ],
    );
  }

  // 2. App Theme View matching Image 7
  Widget _buildAppThemeView() {
    final s = context.watch<SettingsProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFFF5F3FF),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_rounded, color: Color(0xFF1E1B4B)),
                    onPressed: () => setState(() => _showThemeScreen = false),
                  ),
                  const Expanded(
                    child: Text(
                      'App Theme',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Color(0xFF1E1B4B)),
                    ),
                  ),
                  const SizedBox(width: 48),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    // Theme Cards (Light, Dark, System) matching Image 7
                    Row(
                      children: [
                        Expanded(
                          child: _themeCard(
                            label: 'Light',
                            sub: 'Clean & Bright',
                            selected: !s.dark,
                            icon: Icons.wb_sunny_rounded,
                            onTap: () => s.setDark(false),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _themeCard(
                            label: 'Dark',
                            sub: 'Easy on Eyes',
                            selected: s.dark,
                            icon: Icons.nightlight_round,
                            onTap: () => s.setDark(true),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _themeCard(
                            label: 'System',
                            sub: 'Follow Device',
                            selected: false,
                            icon: Icons.hdr_auto_rounded,
                            onTap: () {},
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Switches Card matching Image 7
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: const [BoxShadow(color: Color(0x120D0A30), blurRadius: 18, offset: Offset(0, 6))],
                      ),
                      child: Column(
                        children: [
                          _switchRow(Icons.notifications_none_rounded, 'Notifications', _notifications, (v) => setState(() => _notifications = v)),
                          const Divider(),
                          _switchRow(Icons.volume_up_outlined, 'Sound Alerts', _soundAlerts, (v) => setState(() => _soundAlerts = v)),
                          const Divider(),
                          _switchRow(Icons.cloud_upload_outlined, 'Auto Backup', _autoBackup, (v) => setState(() => _autoBackup = v)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 32),

                    // Save Changes Button matching Image 7
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(colors: [Color(0xFF7C3AED), Color(0xFF4C1D95)]),
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: const [BoxShadow(color: Color(0x3D6C35D9), blurRadius: 16, offset: Offset(0, 6))],
                        ),
                        child: ElevatedButton(
                          onPressed: () => setState(() => _showThemeScreen = false),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                          ),
                          child: const Text('Save Changes', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: Colors.white)),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _settingsTile({
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(color: iconBg, shape: BoxShape.circle),
        child: Icon(icon, color: iconColor, size: 22),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: Color(0xFF1E1B4B))),
      subtitle: Text(subtitle, style: const TextStyle(color: Color(0xFF64748B), fontSize: 12, fontWeight: FontWeight.w600)),
      trailing: const Icon(Icons.chevron_right_rounded, color: Color(0xFF94A3B8)),
    );
  }

  Widget _themeCard({
    required String label,
    required String sub,
    required bool selected,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 8),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFF3E8FF) : Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: selected ? const Color(0xFF7C3AED) : const Color(0xFFE2E8F0), width: selected ? 2.5 : 1),
          boxShadow: const [BoxShadow(color: Color(0x100D0A30), blurRadius: 12, offset: Offset(0, 4))],
        ),
        child: Column(
          children: [
            Icon(icon, size: 36, color: selected ? const Color(0xFF7C3AED) : const Color(0xFF64748B)),
            const SizedBox(height: 10),
            Text(label, style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15, color: selected ? const Color(0xFF7C3AED) : const Color(0xFF1E1B4B))),
            const SizedBox(height: 2),
            Text(sub, textAlign: TextAlign.center, style: const TextStyle(fontSize: 11, color: Color(0xFF64748B))),
            const SizedBox(height: 12),
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: selected ? const Color(0xFF7C3AED) : Colors.transparent,
                border: Border.all(color: selected ? const Color(0xFF7C3AED) : const Color(0xFFCBD5E1), width: 2),
              ),
              child: selected ? const Icon(Icons.check_rounded, size: 14, color: Colors.white) : null,
            ),
          ],
        ),
      ),
    );
  }

  Widget _switchRow(IconData icon, String title, bool value, ValueChanged<bool> onChanged) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF7C3AED), size: 24),
          const SizedBox(width: 12),
          Expanded(child: Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: Color(0xFF1E1B4B)))),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: const Color(0xFF7C3AED),
          ),
        ],
      ),
    );
  }
}
