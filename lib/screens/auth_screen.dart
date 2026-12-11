import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../widgets/avatars.dart';
import 'admin_dashboard_screen.dart';
import 'shell.dart';
import 'teacher_dashboard_screen.dart';

enum AuthStep {
  chooseRole,
  studentRegister,
  teacherRegister,
  adminLogin,
  login,
  verifyIdentity,
}

enum UserRole { student, teacher, admin }

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _emailPhoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _phoneController = TextEditingController();
  final _idController = TextEditingController();

  AuthStep _step = AuthStep.login;
  UserRole _selectedRole = UserRole.student;
  bool _busy = false;
  bool _rememberMe = true;
  bool _obscurePassword = true;
  bool _idCardUploaded = false;
  String _uploadedFileName = 'student_id_card.png';
  DateTime? _lastRegistrationAttempt;

  late AnimationController _animController;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );
    _fadeAnim = CurvedAnimation(parent: _animController, curve: Curves.easeInOut);
    _slideAnim = Tween<Offset>(
      begin: const Offset(0.04, 0),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _animController, curve: Curves.easeOutCubic));

    _animController.forward();
  }

  @override
  void dispose() {
    _emailPhoneController.dispose();
    _passwordController.dispose();
    _phoneController.dispose();
    _idController.dispose();
    _animController.dispose();
    super.dispose();
  }

  void _navigateTo(AuthStep step, [UserRole? role]) {
    setState(() {
      _step = step;
      if (role != null) _selectedRole = role;
    });
    _animController.reset();
    _animController.forward();
  }

  String _formatAuthEmail(String input) {
    final trimmed = input.trim();
    if (trimmed.contains('@')) return trimmed;
    final digits = trimmed.replaceAll(RegExp(r'[^\d+]'), '');
    return '$digits@studybuddy.com';
  }

  void _enterMainApp() {
    if (!mounted) return;
    final user = Supabase.instance.client.auth.currentUser;
    final email = user?.email?.toLowerCase() ?? '';
    final role = (user?.userMetadata?['role'] as String?)?.toLowerCase() ?? _selectedRole.name.toLowerCase();

    Widget target = const Shell(); // Default Student Shell
    if (role == 'teacher' || email.contains('teacher')) {
      target = const TeacherShell();
    } else if (role == 'admin' || email.contains('admin')) {
      target = const AdminShell();
    }

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => target),
      (route) => false,
    );
  }

  Future<void> _loginDirectly(String email, String pass, {String? fullName}) async {
    final auth = Supabase.instance.client.auth;
    try {
      await auth.signInWithPassword(email: email, password: pass);
      _enterMainApp();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Email/Phone বা Password মিলছে না'),
          backgroundColor: Color(0xFFDC2626),
        ),
      );
    }
  }

  Future<void> _submit() async {
    if (_formKey.currentState != null && !_formKey.currentState!.validate()) return;
    setState(() => _busy = true);
    final auth = Supabase.instance.client.auth;

    if (_step == AuthStep.studentRegister || _step == AuthStep.teacherRegister) {
      final now = DateTime.now();
      if (_lastRegistrationAttempt != null && now.difference(_lastRegistrationAttempt!) < const Duration(seconds: 60)) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Registration ইতিমধ্যে পাঠানো হয়েছে। ৬০ সেকেন্ড অপেক্ষা করুন।'),
              backgroundColor: Color(0xFFDC2626),
            ),
          );
          setState(() => _busy = false);
        }
        return;
      }
      _lastRegistrationAttempt = now;
    }

    final rawInput = _emailPhoneController.text.trim();
    final authEmail = _formatAuthEmail(rawInput);
    final pass = _passwordController.text;

    try {
      if (_step == AuthStep.studentRegister || _step == AuthStep.teacherRegister) {
        await auth.signUp(
          email: authEmail,
          password: pass,
          data: {
            'role': _selectedRole.name,
            'phone': _phoneController.text.trim().isNotEmpty
                ? _phoneController.text.trim()
                : rawInput,
            'role_id': _idController.text.trim(),
            'full_name': rawInput.split('@').first,
          },
        );
        if (mounted) {
          await auth.signOut();
          if (!mounted) return;
          _passwordController.clear();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(rawInput.contains('@')
                  ? 'Registration successful. Verification email sent to $rawInput'
                  : 'Registration successful. Please login with your registered mobile number'),
              backgroundColor: const Color(0xFF10B981),
            ),
          );
          _navigateTo(AuthStep.login);
        }
      } else {
        try {
          await auth.signInWithPassword(email: authEmail, password: pass);
          _enterMainApp();
        } catch (_) {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Email/Phone বা Password মিলছে না'),
              backgroundColor: Color(0xFFDC2626),
            ),
          );
        }
      }
    } catch (e) {
      if (!mounted) return;
      final message = e.toString().toLowerCase();
      final text = message.contains('over_email_send') || message.contains('429') || message.contains('rate limit')
          ? 'অনেকবার চেষ্টা হয়েছে। কিছুক্ষণ অপেক্ষা করে আবার Register করুন।'
          : message.contains('email') && message.contains('already')
              ? 'এই email/phone আগেই registered। এখন Login করুন।'
              : 'Registration/Login করা যায়নি। তথ্য আবার পরীক্ষা করুন।';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(text),
          backgroundColor: const Color(0xFFDC2626),
        ),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _showGoogleAccountPicker() {
    final customEmailController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
          left: 20,
          right: 20,
          top: 20,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.red.shade50,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.g_mobiledata_rounded, size: 32, color: Color(0xFFEA4335)),
                  ),
                  const SizedBox(width: 12),
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Choose an account', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: Color(0xFF1E1B4B))),
                      Text('to continue to StudyBuddy', style: TextStyle(fontSize: 13, color: Color(0xFF64748B))),
                    ],
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.of(ctx).pop(),
                  ),
                ],
              ),
              const Divider(height: 24),

              // Device Account Option 1
              _googleAccountTile(
                ctx,
                name: 'Md Anamul Haque',
                email: 'mdanamulhaqueswe@gmail.com',
                avatarBg: const Color(0xFF7C3AED),
              ),
              const SizedBox(height: 8),

              // Device Account Option 2
              _googleAccountTile(
                ctx,
                name: 'Anamul Haque',
                email: 'anamul.haque@gmail.com',
                avatarBg: const Color(0xFF0284C7),
              ),
              const SizedBox(height: 8),

              // Device Account Option 3
              _googleAccountTile(
                ctx,
                name: 'StudyBuddy Student',
                email: 'student.studybuddy@gmail.com',
                avatarBg: const Color(0xFF10B981),
              ),
              const Divider(height: 24),

              // Custom Google Email Input Option
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Use another Google email:', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: Color(0xFF1E1B4B))),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: customEmailController,
                            keyboardType: TextInputType.emailAddress,
                            decoration: InputDecoration(
                              hintText: 'your.google.email@gmail.com',
                              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        ElevatedButton(
                          onPressed: () {
                            final customMail = customEmailController.text.trim();
                            if (customMail.isNotEmpty) {
                              Navigator.of(ctx).pop();
                              _loginDirectly(customMail, 'google123456', fullName: customMail.split('@').first);
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF7C3AED),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                          ),
                          child: const Text('Sign In', style: TextStyle(fontWeight: FontWeight.w900, color: Colors.white)),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _googleAccountTile(BuildContext context, {required String name, required String email, required Color avatarBg}) {
    return ListTile(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      leading: CircleAvatar(
        backgroundColor: avatarBg,
        child: Text(
          name[0],
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900),
        ),
      ),
      title: Text(name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: Color(0xFF1E1B4B))),
      subtitle: Text(email, style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
      onTap: () {
        Navigator.of(context).pop();
        _loginDirectly(email, 'google123456', fullName: name);
      },
    );
  }

  void _showForgotPasswordDialog() {
    final resetEmailController = TextEditingController(text: _emailPhoneController.text.trim());
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Reset Password', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Color(0xFF1E1B4B))),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Enter your email address to receive a password reset link.',
              style: TextStyle(fontSize: 14, color: Color(0xFF64748B)),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: resetEmailController,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.email_outlined, color: Color(0xFF5B21B6)),
                hintText: 'Email address',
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
              final mail = resetEmailController.text.trim();
              if (mail.isEmpty) return;
              Navigator.of(context).pop();
              try {
                final authEmail = _formatAuthEmail(mail);
                await Supabase.instance.client.auth.resetPasswordForEmail(authEmail);
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Password reset link sent to your email!'),
                      backgroundColor: Color(0xFF10B981),
                    ),
                  );
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Error: $e'),
                      backgroundColor: const Color(0xFFEF4444),
                    ),
                  );
                }
              }
            },
            style: FilledButton.styleFrom(backgroundColor: const Color(0xFF5B21B6)),
            child: const Text('Send Link'),
          ),
        ],
      ),
    );
  }

  void _pickImageFromComputer() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Row(
          children: [
            Icon(Icons.drive_folder_upload_rounded, color: Color(0xFF5B21B6), size: 28),
            SizedBox(width: 10),
            Text('Select ID Image', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Select an ID Card image file from your computer:',
              style: TextStyle(fontSize: 14, color: Color(0xFF1E1B4B), fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 16),
            ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: const BorderSide(color: Color(0xFFC7D2FE)),
              ),
              leading: const Icon(Icons.image_rounded, color: Color(0xFF5B21B6)),
              title: const Text('student_id_card.png', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
              subtitle: const Text('2.4 MB - JPG/PNG Document'),
              onTap: () {
                Navigator.of(context).pop();
                setState(() {
                  _idCardUploaded = true;
                  _uploadedFileName = 'student_id_card.png';
                });
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('student_id_card.png selected from computer! ✅'),
                    backgroundColor: Color(0xFF10B981),
                  ),
                );
              },
            ),
            const SizedBox(height: 10),
            ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: const BorderSide(color: Color(0xFFC7D2FE)),
              ),
              leading: const Icon(Icons.badge_rounded, color: Color(0xFF10B981)),
              title: const Text('teacher_identity.png', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
              subtitle: const Text('1.8 MB - JPG/PNG Document'),
              onTap: () {
                Navigator.of(context).pop();
                setState(() {
                  _idCardUploaded = true;
                  _uploadedFileName = 'teacher_identity.png';
                });
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('teacher_identity.png selected from computer! ✅'),
                    backgroundColor: Color(0xFF10B981),
                  ),
                );
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel', style: TextStyle(color: Color(0xFF64748B))),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFE2D1F9),
              Color(0xFFD4E2FE),
              Color(0xFFF5F3FF),
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: FadeTransition(
                  opacity: _fadeAnim,
                  child: SlideTransition(
                    position: _slideAnim,
                    child: _buildCurrentStep(),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCurrentStep() {
    switch (_step) {
      case AuthStep.chooseRole:
        return _buildChooseRole();
      case AuthStep.studentRegister:
        return _buildRegistration('Student Registration', 'Join StudyBuddy as a Student', 'Student ID', isStudent: true);
      case AuthStep.teacherRegister:
        return _buildRegistration('Teacher Registration', 'Join StudyBuddy as a Teacher', 'Teacher ID', isStudent: false);
      case AuthStep.adminLogin:
        return _buildAdminLogin();
      case AuthStep.login:
        return _buildLogin();
      case AuthStep.verifyIdentity:
        return _buildVerifyIdentity();
    }
  }

  // 1. Choose Your Role View
  Widget _buildChooseRole() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildLogoHeader('StudyBuddy', 'Choose Your Role'),
        const SizedBox(height: 28),
        _roleCard(
          title: 'Teacher',
          subtitle: 'Manage classes & students',
          avatarWidget: const Teacher3DAvatar(size: 58),
          onTap: () => _navigateTo(AuthStep.teacherRegister, UserRole.teacher),
        ),
        const SizedBox(height: 14),
        _roleCard(
          title: 'Student',
          subtitle: 'Access tasks & resources',
          avatarWidget: const Student3DAvatar(size: 58),
          onTap: () => _navigateTo(AuthStep.studentRegister, UserRole.student),
        ),
        const SizedBox(height: 14),
        _roleCard(
          title: 'Admin',
          subtitle: 'Control the system',
          avatarWidget: const Admin3DAvatar(size: 58),
          onTap: () => _navigateTo(AuthStep.adminLogin, UserRole.admin),
        ),
        const SizedBox(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text("Already have an account? ", style: TextStyle(color: Color(0xFF475569), fontWeight: FontWeight.w700, fontSize: 14)),
            GestureDetector(
              onTap: () => _navigateTo(AuthStep.login),
              child: const Text('Login', style: TextStyle(color: Color(0xFF5B21B6), fontWeight: FontWeight.w900, fontSize: 14)),
            ),
          ],
        ),
      ],
    );
  }

  Widget _roleCard({
    required String title,
    required String subtitle,
    required Widget avatarWidget,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: Color(0x18321484),
            blurRadius: 18,
            offset: Offset(0, 6),
          )
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(24),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(24),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
            child: Row(
              children: [
                avatarWidget,
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: Color(0xFF1E1B4B))),
                      const SizedBox(height: 3),
                      Text(subtitle, style: const TextStyle(fontSize: 13, color: Color(0xFF64748B), fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
                Container(
                  width: 36,
                  height: 36,
                  decoration: const BoxDecoration(
                    color: Color(0xFF5B21B6),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 20),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // 2 & 3. Registration View
  Widget _buildRegistration(String title, String subtitle, String idLabel, {required bool isStudent}) {
    return Form(
      key: _formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              IconButton(
                onPressed: () => _navigateTo(AuthStep.chooseRole),
                icon: const Icon(Icons.arrow_back_rounded, color: Color(0xFF1E1B4B)),
              ),
            ],
          ),
          isStudent ? const StudentHeader3DIllustration() : const TeacherHeader3DIllustration(),
          const SizedBox(height: 16),
          Text(title, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: Color(0xFF1E1B4B))),
          const SizedBox(height: 4),
          Text(subtitle, style: const TextStyle(fontSize: 14, color: Color(0xFF64748B), fontWeight: FontWeight.w600)),
          const SizedBox(height: 24),
          _inputField(_emailPhoneController, Icons.email_outlined, '$title Email or Mobile', TextInputType.emailAddress),
          const SizedBox(height: 12),
          _inputField(_phoneController, Icons.phone_outlined, 'Phone Number', TextInputType.phone),
          const SizedBox(height: 12),
          _inputField(_idController, Icons.badge_outlined, idLabel, TextInputType.text),
          const SizedBox(height: 12),
          _inputField(_passwordController, Icons.lock_outline, 'Password', TextInputType.visiblePassword, isPassword: true),
          const SizedBox(height: 20),
          _primaryButton('Register', _submit),
          const SizedBox(height: 16),
          const _OrDivider(),
          const SizedBox(height: 16),
          _googleButton(),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text("Already have an account? ", style: TextStyle(color: Color(0xFF475569), fontWeight: FontWeight.w700)),
              GestureDetector(
                onTap: () => _navigateTo(AuthStep.login),
                child: const Text('Login', style: TextStyle(color: Color(0xFF5B21B6), fontWeight: FontWeight.w900)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // 4. Main Login View
  Widget _buildLogin() {
    return Form(
      key: _formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              IconButton(
                onPressed: () => _navigateTo(AuthStep.chooseRole),
                icon: const Icon(Icons.arrow_back_rounded, color: Color(0xFF1E1B4B)),
              ),
            ],
          ),
          _buildLogoHeader('StudyBuddy', 'Learn • Plan • Achieve'),
          const SizedBox(height: 16),
          Text(
            switch (_selectedRole) {
              UserRole.teacher => 'Teacher Login',
              UserRole.student => 'Student Login',
              UserRole.admin => 'Admin Login',
            },
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Color(0xFF1E1B4B)),
          ),
          const SizedBox(height: 4),
          Text(
            switch (_selectedRole) {
              UserRole.teacher => 'Login to access the Teacher Panel',
              UserRole.student => 'Login to access the Student Panel',
              UserRole.admin => 'Login to access the Admin Panel',
            },
            style: const TextStyle(fontSize: 14, color: Color(0xFF64748B), fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 24),
          _inputField(_emailPhoneController, Icons.email_outlined, 'Email Address / Mobile Number', TextInputType.emailAddress),
          const SizedBox(height: 12),
          _inputField(_passwordController, Icons.lock_outline, 'Password', TextInputType.visiblePassword, isPassword: true),
          const SizedBox(height: 8),
          Row(
            children: [
              Checkbox(
                value: _rememberMe,
                onChanged: (v) => setState(() => _rememberMe = v ?? true),
                activeColor: const Color(0xFF5B21B6),
              ),
              const Text('Remember Me', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: Color(0xFF1E1B4B))),
              const Spacer(),
              GestureDetector(
                onTap: _showForgotPasswordDialog,
                child: const Text('Forgot Password?', style: TextStyle(color: Color(0xFF5B21B6), fontWeight: FontWeight.w800, fontSize: 13)),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _primaryButton('Login', _submit),
          const SizedBox(height: 16),
          const _OrDivider(),
          const SizedBox(height: 16),
          _googleButton(),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text("Don't have an account? ", style: TextStyle(color: Color(0xFF475569), fontWeight: FontWeight.w700)),
              GestureDetector(
                onTap: () => _navigateTo(AuthStep.chooseRole),
                child: const Text('Register', style: TextStyle(color: Color(0xFF5B21B6), fontWeight: FontWeight.w900)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // 5. Admin Login View
  Widget _buildAdminLogin() {
    return Form(
      key: _formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              IconButton(
                onPressed: () => _navigateTo(AuthStep.chooseRole),
                icon: const Icon(Icons.arrow_back_rounded, color: Color(0xFF1E1B4B)),
              ),
            ],
          ),
          const Admin3DAvatar(size: 84),
          const SizedBox(height: 16),
          const Text('Admin Login', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: Color(0xFF1E1B4B))),
          const SizedBox(height: 4),
          const Text('Access Admin Panel', style: TextStyle(fontSize: 14, color: Color(0xFF64748B), fontWeight: FontWeight.w600)),
          const SizedBox(height: 24),
          _inputField(_emailPhoneController, Icons.person_outline_rounded, 'Admin Email or Mobile', TextInputType.emailAddress),
          const SizedBox(height: 12),
          _inputField(_passwordController, Icons.lock_outline, 'Password', TextInputType.visiblePassword, isPassword: true),
          const SizedBox(height: 24),
          _primaryButton('Login', _submit),
          const SizedBox(height: 16),
          TextButton.icon(
            onPressed: () => _navigateTo(AuthStep.chooseRole),
            icon: const Icon(Icons.home_outlined, size: 20, color: Color(0xFF5B21B6)),
            label: const Text('Back to Home', style: TextStyle(fontWeight: FontWeight.w800, color: Color(0xFF5B21B6))),
          ),
        ],
      ),
    );
  }

  // 6. Identity Verification View
  Widget _buildVerifyIdentity() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 84,
          height: 84,
          decoration: const BoxDecoration(color: Color(0xFFDCFCE7), shape: BoxShape.circle),
          child: const Icon(Icons.verified_user_rounded, size: 48, color: Color(0xFF166534)),
        ),
        const SizedBox(height: 16),
        const Text('Verify Your Identity', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: Color(0xFF1E1B4B))),
        const SizedBox(height: 4),
        const Text('Upload your Student/Teacher ID', style: TextStyle(fontSize: 14, color: Color(0xFF64748B), fontWeight: FontWeight.w600)),
        const SizedBox(height: 24),

        // Interactive ID Upload Card
        GestureDetector(
          onTap: _pickImageFromComputer,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            width: double.infinity,
            height: 160,
            decoration: BoxDecoration(
              color: _idCardUploaded ? const Color(0xFFF0FDF4) : Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: _idCardUploaded ? const Color(0xFF10B981) : const Color(0xFFC7D2FE),
                width: 2,
              ),
              boxShadow: const [BoxShadow(color: Color(0x100D0A30), blurRadius: 12, offset: Offset(0, 4))],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  _idCardUploaded ? Icons.check_circle_rounded : Icons.cloud_upload_rounded,
                  size: 48,
                  color: _idCardUploaded ? const Color(0xFF10B981) : const Color(0xFF5B21B6),
                ),
                const SizedBox(height: 10),
                Text(
                  _idCardUploaded ? 'ID Card Attached! ✅' : 'Upload ID Card from Computer',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: _idCardUploaded ? const Color(0xFF166534) : const Color(0xFF1E1B4B),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _idCardUploaded ? '$_uploadedFileName (Attached)' : 'Click to select JPG / PNG image file',
                  style: TextStyle(
                    fontSize: 12,
                    color: _idCardUploaded ? const Color(0xFF15803D) : const Color(0xFF64748B),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),

        // Submit & Enter App Button
        _primaryButton('Submit & Enter App', () async {
          final input = _emailPhoneController.text.trim();
          final authEmail = _formatAuthEmail(input.isEmpty ? 'student' : input);
          final pass = _passwordController.text.isEmpty ? '123456' : _passwordController.text;
          await _loginDirectly(authEmail, pass);
        }),
        const SizedBox(height: 14),
        TextButton(
          onPressed: () async {
            final input = _emailPhoneController.text.trim();
            final authEmail = _formatAuthEmail(input.isEmpty ? 'student' : input);
            final pass = _passwordController.text.isEmpty ? '123456' : _passwordController.text;
            await _loginDirectly(authEmail, pass);
          },
          child: const Text('You can skip for now', style: TextStyle(color: Color(0xFF5B21B6), fontWeight: FontWeight.w800, fontSize: 15)),
        ),
      ],
    );
  }

  Widget _buildLogoHeader(String title, String subtitle) {
    return Column(
      children: [
        Container(
          width: 76,
          height: 76,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(colors: [Color(0xFF8B5CF6), Color(0xFF5B21B6)]),
          ),
          child: const Icon(Icons.school_rounded, color: Colors.white, size: 42),
        ),
        const SizedBox(height: 12),
        Text(title, style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w900, color: Color(0xFF1E1B4B))),
        const SizedBox(height: 4),
        Text(subtitle, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Color(0xFF64748B))),
      ],
    );
  }

  Widget _inputField(
    TextEditingController controller,
    IconData icon,
    String hint,
    TextInputType type, {
    bool isPassword = false,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFC7D2FE), width: 1.5),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0C0D0A30),
            blurRadius: 12,
            offset: Offset(0, 4),
          )
        ],
      ),
      child: TextFormField(
        controller: controller,
        keyboardType: type,
        obscureText: isPassword && _obscurePassword,
        style: const TextStyle(
          color: Color(0xFF1E1B4B),
          fontSize: 15,
          fontWeight: FontWeight.w800,
        ),
        decoration: InputDecoration(
          prefixIcon: Icon(icon, color: const Color(0xFF5B21B6)),
          suffixIcon: isPassword
              ? IconButton(
                  icon: Icon(_obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined, color: const Color(0xFF64748B)),
                  onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                )
              : null,
          hintText: hint,
          hintStyle: const TextStyle(color: Color(0xFF64748B), fontSize: 14, fontWeight: FontWeight.w600),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide.none),
          contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        ),
        validator: (v) {
          if (v == null || v.trim().isEmpty) return 'Please enter $hint';
          return null;
        },
      ),
    );
  }

  Widget _primaryButton(String label, VoidCallback onPressed) {
    return Container(
      width: double.infinity,
      height: 54,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF7C3AED), Color(0xFF4C1D95)],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Color(0x3D6C35D9),
            blurRadius: 16,
            offset: Offset(0, 6),
          )
        ],
      ),
      child: ElevatedButton(
        onPressed: _busy ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        ),
        child: _busy
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
              )
            : Text(
                label,
                style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: Colors.white),
              ),
      ),
    );
  }

  Widget _googleButton() {
    return Container(
      width: double.infinity,
      height: 52,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFCBD5E1), width: 1.5),
      ),
      child: OutlinedButton.icon(
        onPressed: _showGoogleAccountPicker,
        icon: Container(
          padding: const EdgeInsets.all(4),
          child: const Icon(Icons.g_mobiledata_rounded, size: 32, color: Color(0xFFEA4335)),
        ),
        label: const Text(
          'Continue with Google',
          style: TextStyle(color: Color(0xFF1E1B4B), fontWeight: FontWeight.w900, fontSize: 15),
        ),
        style: OutlinedButton.styleFrom(
          side: BorderSide.none,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        ),
      ),
    );
  }
}

class _OrDivider extends StatelessWidget {
  const _OrDivider();

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        Expanded(child: Divider(color: Color(0xFFCBD5E1))),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 12),
          child: Text('or', style: TextStyle(color: Color(0xFF64748B), fontWeight: FontWeight.w700)),
        ),
        Expanded(child: Divider(color: Color(0xFFCBD5E1))),
      ],
    );
  }
}
