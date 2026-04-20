import 'package:flutter/material.dart';
import 'package:psycho_app/core/theme/app_colors.dart';
import 'package:psycho_app/core/widgets/modern_background.dart';
import 'package:psycho_app/presentation/widgets/app_text.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigateToHome();
  }

  _navigateToHome() async {
    await Future.delayed(const Duration(seconds: 3));
    if (mounted) {
      Navigator.pushReplacementNamed(context, '/access');
    }
  }

  @override
  Widget build(BuildContext context) {
    return ModernBackground(
      child: Scaffold(
        backgroundColor: Colors.white,
        body: ModernBackground(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(
                  'assets/icon/icon.png',
                  width: 150,
                  height: 150,
                  errorBuilder: (context, error, stackTrace) {
                    return  Icon(Icons.psychology, size: 100, color: AppColors.primaryColor);
                  },
                ),
                const SizedBox(height: 24),
                
                AppText(text: 'TP-I', color: AppColors.primaryColor, fontSize: 28, fontWeight: FontWeight.w900,),
                const CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(AppColors.primaryColor),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
