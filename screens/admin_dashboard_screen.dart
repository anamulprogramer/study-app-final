import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as supabase;

import 'settings_screen.dart';

class AdminShell extends StatefulWidget {
  const AdminShell({super.key});

  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  int _index = 1; // Default to 'Users' tab as shown in the image

  @override
  Widget build(BuildContext context) {
    final pages = [
      const AdminHomeScreen(),
      const AdminUserManagementScreen(),
      const AdminReportsScreen(),
      Scaffold(
        backgroundColor: const Color(0xFF07021A),
        appBar: AppBar(
          backgroundColor: const Color(0xFF07021A),
          title: const Text('Admin Settings', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900)),
          iconTheme: const IconThemeData(color: Colors.white),
        ),
        body: const SettingsScreen(),
      ),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFF07021A),
      body: IndexedStack(index: _index, children: pages),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Color(0xFF0B0526),
          border: Border(top: BorderSide(color: Color(0xFF1E1442), width: 1)),
        ),
        child: BottomNavigationBar(
          currentIndex: _index,
          onTap: (i) => setState(() => _index = i),
          backgroundColor: const Color(0xFF0B0526),
          selectedItemColor: const Color(0xFF8B5CF6),
          unselectedItemColor: const Color(0xFF64748B),
          type: BottomNavigationBarType.fixed,
          elevation: 0,
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.dashboard_rounded), label: 'Overview'),
            BottomNavigationBarItem(icon: Icon(Icons.people_rounded), label: 'Users'),
            BottomNavigationBarItem(icon: Icon(Icons.show_chart_rounded), label: 'Reports'),
            BottomNavigationBarItem(icon: Icon(Icons.settings_rounded), label: 'Settings'),
          ],
        ),
      ),
    );
  }
}

class AdminHomeScreen extends StatelessWidget {
  const AdminHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF07021A),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Text('Overview', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: Colors.white)),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.logout, color: Colors.white),
                    onPressed: () async {
                      await supabase.Supabase.instance.client.auth.signOut();
                    },
                  ),
                ],
              ),
              const SizedBox(height: 20),
              const Row(
                children: [
                  Expanded(child: _DarkStatCard(title: 'Total Users', value: '54', color: Color(0xFF8B5CF6))),
                  SizedBox(width: 12),
                  Expanded(child: _DarkStatCard(title: 'Teachers', value: '4', color: Color(0xFF10B981))),
                  SizedBox(width: 12),
                  Expanded(child: _DarkStatCard(title: 'Students', value: '48', color: Color(0xFF38BDF8))),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Manage Users Screen matching exact Image Design
class AdminUserManagementScreen extends StatefulWidget {
  const AdminUserManagementScreen({super.key});

  @override
  State<AdminUserManagementScreen> createState() => _AdminUserManagementScreenState();
}

class _AdminUserManagementScreenState extends State<AdminUserManagementScreen> {
  final List<Map<String, dynamic>> _userList = [
    {
      'name': 'Admin',
      'role': 'admin',
      'email': 'admin@studybuddy.app',
      'active': true,
    },
    {
      'name': 'anamul',
      'role': 'teacher',
      'email': 'teacher@gmail.com',
      'active': true,
    },
    {
      'name': 'anamul',
      'role': 'teacher',
      'email': 'teacher12345@gmail.com',
      'active': true,
    },
    {
      'name': 'anamul',
      'role': 'student',
      'email': 'anamul1234@gmail.com',
      'active': true,
    },
    {
      'name': 'Anamul Haque',
      'role': 'student',
      'email': 'student@studybuddy.app',
      'active': true,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF07021A),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title Header matching Image
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 20, 20, 16),
              child: Text(
                'Manage Users',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ),
              ),
            ),

            // User List Matching Image
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: _userList.length,
                itemBuilder: (ctx, i) {
                  final u = _userList[i];
                  final name = u['name'] as String;
                  final role = u['role'] as String;
                  final email = u['email'] as String;
                  final active = u['active'] as bool;

                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    decoration: BoxDecoration(
                      color: const Color(0xFF11082C),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0xFF1E1442), width: 1),
                    ),
                    child: Row(
                      children: [
                        // Circle Avatar 'A'
                        CircleAvatar(
                          radius: 20,
                          backgroundColor: const Color(0xFF22164D),
                          child: Text(
                            name[0].toUpperCase(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w900,
                              fontSize: 16,
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),

                        // Name, Role & Email, Active Status
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                name,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 17,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '$role • $email',
                                style: const TextStyle(
                                  color: Color(0xFF8B85AC),
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                active ? 'Active' : 'Inactive',
                                style: TextStyle(
                                  color: active ? const Color(0xFF10B981) : const Color(0xFFEF4444),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Purple Toggle Switch matching Image
                        Switch(
                          value: active,
                          activeThumbColor: Colors.white,
                          activeTrackColor: const Color(0xFF6366F1),
                          inactiveThumbColor: const Color(0xFF475569),
                          inactiveTrackColor: const Color(0xFF1E1442),
                          onChanged: (val) {
                            setState(() {
                              u['active'] = val;
                            });
                          },
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AdminReportsScreen extends StatelessWidget {
  const AdminReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Color(0xFF07021A),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Reports & System Health', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: Colors.white)),
              SizedBox(height: 20),
              _DarkStatCard(title: 'Active Conns', value: '7 / 60', color: Color(0xFF10B981)),
            ],
          ),
        ),
      ),
    );
  }
}

class _DarkStatCard extends StatelessWidget {
  const _DarkStatCard({required this.title, required this.value, required this.color});
  final String title;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF11082C),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF1E1442)),
      ),
      child: Column(
        children: [
          Text(value, style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: color)),
          const SizedBox(height: 4),
          Text(title, style: const TextStyle(fontSize: 12, color: Color(0xFF8B85AC), fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}
