import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/modern_background.dart';
import '../blocs/result_bloc.dart';
import '../blocs/question_bloc.dart';
import '../widgets/app_button.dart';

class ResultPage extends StatelessWidget {
  const ResultPage({super.key});

  @override
  Widget build(BuildContext context) {
    var screen = MediaQuery.of(context).size.width;
    return Scaffold(
      body: ModernBackground(
        child: SingleChildScrollView(
          child: BlocBuilder<ResultBloc, ResultState>(
            builder: (context, state) {
              if (state is ResultLoading) {
                return const SizedBox(
                  height: 600,
                  child: Center(child: CircularProgressIndicator(color: AppColors.primaryColor)),
                );
              }

              if (state is ResultSaved) {
                final mbtiType = state.mbtiType;
                final code = state.code;
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Container(
                      constraints:  BoxConstraints(maxWidth: screen>400? 700 : 400),
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const SizedBox(height: 20),
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.green.withOpacity(0.1),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.check_circle, size: 60, color: Colors.green),
                          ),
                          const SizedBox(height: 24),
                          const Text(
                            "Test Terminé avec succès !",
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                              fontFamily: 'PoppinsBold',
                            ),
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            "Votre profil a été analysé. Pour des raisons de confidentialité, votre résultat est sécurisé.",
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 15, color: AppColors.textSecondary),
                          ),
                          const SizedBox(height: 32),
                          Stack(
                            alignment: Alignment.center,
                            children: [
                              Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(24),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.primaryColor.withOpacity(0.1),
                                      blurRadius: 20,
                                      offset: const Offset(0, 10),
                                    ),
                                  ],
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(24),
                                  child: ImageFiltered(
                                    imageFilter: ImageFilter.blur(sigmaX: 15.0, sigmaY: 15.0),
                                    child: Image.asset(
                                      'assets/images/${mbtiType.toLowerCase()}.png',
                                      width: MediaQuery.of(context).size.width * 0.7,
                                      height: 200,
                                      errorBuilder: (context, error, stackTrace) {
                                        return Container(
                                          height: 200,
                                          width: MediaQuery.of(context).size.width * 0.7,
                                          color: AppColors.white.withOpacity(0.5),
                                          child: const Icon(Icons.psychology, size: 80, color: AppColors.accentColor),
                                        );
                                      },
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: AppColors.white.withOpacity(0.9),
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.1),
                                      blurRadius: 10,
                                    )
                                  ],
                                ),
                                child: const Icon(Icons.lock_outline, color: AppColors.primaryColor, size: 30),
                              ),
                            ],
                          ),
                          const SizedBox(height: 40),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              color: AppColors.white.withOpacity(0.9),
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(color: AppColors.accentColor.withOpacity(0.2)),
                            ),
                            child: Column(
                              children: [
                                const Text(
                                  "VOTRE CODE SÉCURISÉ",
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textSecondary,
                                    letterSpacing: 1.2,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                                  decoration: BoxDecoration(
                                    color: AppColors.accentColor.withOpacity(0.05),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: SelectableText(
                                    code.toUpperCase(),
                                    style: const TextStyle(
                                      fontSize: 26,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 4,
                                      color: AppColors.primaryColor,
                                      fontFamily: 'PoppinsBold',
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 32),
                          const Text(
                            "Transmettez ce code à votre thérapeute pour débloquer votre rapport complet.",
                            textAlign: TextAlign.center,

                            style: TextStyle(
                              fontSize: 14,
                              color: AppColors.secondaryColor,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 48),
                          AppButton(
                            onTap: () {
                              context.read<QuestionBloc>().add(RestartTest());
                              Navigator.pushNamedAndRemoveUntil(context, '/access', (route) => false);
                            },
                            text: 'Retour à l\'accueil',
                            useGradient: true,
                            backgroundColor: AppColors.white,
                            textColor: AppColors.white,
                            borderColor: AppColors.primaryColor.withOpacity(0.1),
                          ),
                          const SizedBox(height: 24),
                        ],
                      ),
                    ),
                  ),
                );
              }

              if (state is ResultError) {
                return Center(child: Text('Erreur: ${state.message}'));
              }

              return const SizedBox.shrink();
            },
          ),
        ),
      ),
    );
  }
}
