import 'package:flutter/material.dart';

/// 3D Animated Floating Wrapper
class Animated3DFloatingWidget extends StatefulWidget {
  const Animated3DFloatingWidget({
    super.key,
    required this.child,
    this.offsetY = 6.0,
    this.duration = const Duration(milliseconds: 1800),
  });

  final Widget child;
  final double offsetY;
  final Duration duration;

  @override
  State<Animated3DFloatingWidget> createState() => _Animated3DFloatingWidgetState();
}

class _Animated3DFloatingWidgetState extends State<Animated3DFloatingWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
    );
    _animation = Tween<double>(
      begin: 0,
      end: -widget.offsetY,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _controller.repeat(reverse: true);
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, _animation.value),
          child: MouseRegion(
            opaque: false,
            child: child,
          ),
        );
      },
      child: widget.child,
    );
  }
}

/// Student 3D Thumbs Up Character Avatar (For Dashboard Header)
class StudentThumbsUpAvatar extends StatelessWidget {
  const StudentThumbsUpAvatar({super.key, this.height = 125});
  final double height;

  @override
  Widget build(BuildContext context) {
    return Animated3DFloatingWidget(
      offsetY: 6,
      child: SizedBox(
        height: height,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Image.asset(
            'assets/images/student_thumbsup.jpg',
            fit: BoxFit.contain,
            errorBuilder: (_, __, ___) => const Center(
              child: Icon(Icons.face_retouching_natural_rounded, size: 56, color: Colors.white),
            ),
          ),
        ),
      ),
    );
  }
}

/// Teacher 3D Avatar
class Teacher3DAvatar extends StatelessWidget {
  const Teacher3DAvatar({super.key, this.size = 58});
  final double size;

  @override
  Widget build(BuildContext context) {
    return Animated3DFloatingWidget(
      offsetY: 4,
      child: Container(
        width: size,
        height: size,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(colors: [Color(0xFFE2D1F9), Color(0xFFC4B5FD)]),
          boxShadow: [
            BoxShadow(
              color: Color(0x22321484),
              blurRadius: 10,
              offset: Offset(0, 4),
            )
          ],
        ),
        child: ClipOval(
          child: Image.asset(
            'assets/images/teacher_avatar.png',
            width: size,
            height: size,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => const Center(
              child: Icon(Icons.record_voice_over_rounded, color: Color(0xFF5B21B6), size: 30),
            ),
          ),
        ),
      ),
    );
  }
}

/// Student 3D Avatar
class Student3DAvatar extends StatelessWidget {
  const Student3DAvatar({super.key, this.size = 58});
  final double size;

  @override
  Widget build(BuildContext context) {
    return Animated3DFloatingWidget(
      offsetY: 4,
      child: Container(
        width: size,
        height: size,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(colors: [Color(0xFFBAE6FD), Color(0xFF7DD3FC)]),
          boxShadow: [
            BoxShadow(
              color: Color(0x220284C7),
              blurRadius: 10,
              offset: Offset(0, 4),
            )
          ],
        ),
        child: ClipOval(
          child: Image.asset(
            'assets/images/student_avatar.png',
            width: size,
            height: size,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => const Center(
              child: Icon(Icons.school_rounded, color: Color(0xFF0369A1), size: 32),
            ),
          ),
        ),
      ),
    );
  }
}

/// Admin 3D Avatar
class Admin3DAvatar extends StatelessWidget {
  const Admin3DAvatar({super.key, this.size = 58});
  final double size;

  @override
  Widget build(BuildContext context) {
    return Animated3DFloatingWidget(
      offsetY: 4,
      child: Container(
        width: size,
        height: size,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(colors: [Color(0xFF818CF8), Color(0xFF4F46E5)]),
          boxShadow: [
            BoxShadow(
              color: Color(0x224F46E5),
              blurRadius: 10,
              offset: Offset(0, 4),
            )
          ],
        ),
        child: const Center(
          child: Icon(Icons.security_rounded, color: Colors.white, size: 30),
        ),
      ),
    );
  }
}

/// Student Header 3D Illustration Widget
class StudentHeader3DIllustration extends StatelessWidget {
  const StudentHeader3DIllustration({super.key});

  @override
  Widget build(BuildContext context) {
    return Animated3DFloatingWidget(
      offsetY: 6,
      child: Container(
        height: 150,
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFFF0F9FF),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: const Color(0xFFBAE6FD), width: 1.5),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: Image.asset(
            'assets/images/student_avatar.png',
            fit: BoxFit.contain,
            errorBuilder: (_, __, ___) => const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.laptop_mac_rounded, size: 58, color: Color(0xFF0284C7)),
                SizedBox(width: 16),
                Icon(Icons.school_rounded, size: 68, color: Color(0xFF5B21B6)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Teacher Header 3D Illustration Widget
class TeacherHeader3DIllustration extends StatelessWidget {
  const TeacherHeader3DIllustration({super.key});

  @override
  Widget build(BuildContext context) {
    return Animated3DFloatingWidget(
      offsetY: 6,
      child: Container(
        height: 150,
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFFF5F3FF),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: const Color(0xFFDDD6FE), width: 1.5),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: Image.asset(
            'assets/images/teacher_avatar.png',
            fit: BoxFit.contain,
            errorBuilder: (_, __, ___) => const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.cast_for_education_rounded, size: 64, color: Color(0xFF7C3AED)),
                SizedBox(width: 16),
                Icon(Icons.record_voice_over_rounded, size: 68, color: Color(0xFF4C1D95)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
