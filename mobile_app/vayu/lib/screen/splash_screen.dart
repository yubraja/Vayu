import 'package:flutter/material.dart';
import 'package:vayu/models/user.dart';
import 'package:vayu/services/data_load.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat(reverse: true);
  }

  Future<String> getAccessToken() async {
    await Future.delayed(
        const Duration(seconds: 3)); // Ensure at least 3 seconds delay
    User? user = await DataLoad().fetchUser(context);
    return user != null ? '/home' : '/welcome';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Expanded(
            child: FutureBuilder<String>(
              future: getAccessToken(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return LoadingWidget(
                      animationController: _animationController);
                } else if (snapshot.hasError || !snapshot.hasData) {
                  return LoadingWidget(
                      animationController: _animationController);
                } else {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    Navigator.pushReplacementNamed(context, snapshot.data!);
                  });
                  return Container(); // Return an empty container while waiting for navigation
                }
              },
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }
}

class LoadingWidget extends StatelessWidget {
  const LoadingWidget({
    super.key,
    required AnimationController animationController,
  }) : _animationController = animationController;

  final AnimationController _animationController;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      color: Colors.white54,
      child: Center(
        child: AnimatedBuilder(
          animation: _animationController,
          builder: (context, child) {
            return Transform.scale(
              scale: 1.0 + _animationController.value * 0.1,
              child: child,
            );
          },
          child: Image.asset('assets/images/vayu_bg.png'),
        ),
      ),
    );
  }
}
