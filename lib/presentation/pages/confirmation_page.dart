import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:psycho_app/presentation/pages/result_page.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/modern_background.dart';
import '../blocs/question_bloc.dart';
import '../widgets/app_button.dart';
import 'user_info_page.dart';

class ConfirmationPage extends StatelessWidget {
  const ConfirmationPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ModernBackground(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32.0),
            child: Container(
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: AppColors.white.withOpacity(0.8),
                borderRadius: BorderRadius.circular(30),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primaryColor.withOpacity(0.1),
                    blurRadius: 30,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.check_circle_outline, size: 80, color: AppColors.secondaryColor),
                  const SizedBox(height: 24),
                  const Text(
                    "Test Terminé !",
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    "Voulez-vous confirmer vos réponses pour voir votre profil MBTI ?",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 40),
                  AppButton(
                    onTap: () {
                      Navigator.push(
                        context,
                        //MaterialPageRoute(builder: (context) => const UserInfoPage()),
                      MaterialPageRoute(builder: (context) => const ResultPage()),
                      );
                    },
                    text: "Confirmer mes réponses",
                  ),
                  const SizedBox(height: 16),
                  AppButton(
                    onTap: () {
                      context.read<QuestionBloc>().add(RestartTest());
                      Navigator.pushReplacementNamed(context, '/access');
                    },
                    text: "Recommencer le test",
                    useGradient: false,
                    backgroundColor: AppColors.white,
                    textColor: AppColors.primaryColor,
                    borderColor: AppColors.primaryColor.withOpacity(0.1),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
