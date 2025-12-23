import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import 'auth/auth_checker.dart';

class AnimatedSplashScreen extends StatefulWidget {
  const AnimatedSplashScreen({super.key});

  @override
  State<AnimatedSplashScreen> createState() => _AnimatedSplashScreenState();
}

class _AnimatedSplashScreenState extends State<AnimatedSplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late List<Animation<Offset>> _letterAnimations;

  final String appName = 'DocFlow';

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: appName.length * 150 + 1000),
    );


    _letterAnimations = List.generate(appName.length, (index) {
      final beginTime = Duration(milliseconds: 500 + index * 100);
      final endTime = Duration(milliseconds: 500 + index * 100 + 200);

      final interval = Interval(
        beginTime.inMilliseconds / _controller.duration!.inMilliseconds,
        endTime.inMilliseconds / _controller.duration!.inMilliseconds,
        curve: Curves.easeOut,
      );

      return Tween<Offset>(
        begin: const Offset(0, -1.5),
        end: Offset.zero,
      ).animate(CurvedAnimation(
        parent: _controller,
        curve: interval,
      ));
    });

    _controller.forward();


    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        Future.delayed(const Duration(milliseconds: 500), () {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (context) => const AuthChecker()),
          );
        });
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _buildLetter(String letter, int index) {
    return SlideTransition(
      position: _letterAnimations[index],
      child: Text(
        letter,
        style: TextStyle(
          fontSize: 48,
          fontWeight: FontWeight.w900,
          color: (index == 0) ? AppColors.primary : Theme.of(context).textTheme.bodyLarge?.color,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            FadeTransition(
              opacity: Tween<double>(begin: 0.0, end: 1.0).animate(
                CurvedAnimation(parent: _controller, curve: const Interval(0.0, 0.5)),
              ),
              child: Image.asset(
                'assets/images/docflow.png',
                height: 120,
              ),
            ),
            const SizedBox(height: 20),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(appName.length, (index) {
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2.0),
                  child: _buildLetter(appName[index], index),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}