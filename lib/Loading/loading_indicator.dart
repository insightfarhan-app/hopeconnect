import 'package:flutter/material.dart';

class BloodDropLoader extends StatefulWidget {
  const BloodDropLoader(BuildContext context, {super.key});

  @override
  _BloodDropLoaderState createState() => _BloodDropLoaderState();
}

class _BloodDropLoaderState extends State<BloodDropLoader>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat(reverse: true);

    _scaleAnimation = Tween<double>(
      begin: 0.8,
      end: 1.2,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: Icon(
          Icons.bloodtype, // built-in blood drop icon 🩸
          color: Colors.red.shade700,
          size: 70,
        ),
      ),
    );
  }
}
