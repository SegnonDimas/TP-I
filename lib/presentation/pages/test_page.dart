import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:psycho_app/presentation/pages/result_page.dart';
import 'package:psycho_app/presentation/widgets/app_button.dart';
import 'package:psycho_app/presentation/widgets/app_text.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/modern_background.dart';
import '../blocs/question_bloc.dart';
import '../blocs/result_bloc.dart';
import 'confirmation_page.dart';

class TestPage extends StatefulWidget {
  final Map<String, dynamic>? userInfo;
  const TestPage({super.key, this.userInfo});

  @override
  State<TestPage> createState() => _TestPageState();
}

class _TestPageState extends State<TestPage> {
  @override
  void initState() {
    super.initState();
    context.read<QuestionBloc>().add(LoadQuestions());
  }

  @override
  Widget build(BuildContext context) {
    // If userInfo is passed via arguments (from Navigator.pushNamed)
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final info = widget.userInfo ?? args;

    return Scaffold(
      body: ModernBackground(
        child: TestView(userInfo: info),
      ),
    );
  }
}

class TestView extends StatelessWidget {
  final Map<String, dynamic>? userInfo;
  const TestView({super.key, this.userInfo});

  String _formatTime(int seconds) {
    final minutes = (seconds / 60).floor();
    final remainingSeconds = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${remainingSeconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<QuestionBloc, QuestionState>(
      listener: (context, state) {
        if (state.isFinished) {
          _saveResult(context, state, "completed");
        } else if (state.isTimeUp) {
          _saveResult(context, state, "incomplete");
          _showTimeUpDialog(context);
        }
      },
      builder: (context, state) {
        if (state.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state.questions.isEmpty) {
          return const Center(child: Text('Aucune question disponible.'));
        }

        final question = state.questions[state.currentIndex];
        final progress = (state.currentIndex + 1) / state.questions.length;

        var screen = MediaQuery.of(context).size.width;


        return Center(
          child: Container(
            constraints:  BoxConstraints(maxWidth: screen>400? 700 : 400),
            padding: const EdgeInsets.all(24.0),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.psychology, color: AppColors.primaryColor),
                        onPressed: () => Navigator.pushNamed(context, '/login'),
                      ),
                      const Expanded(
                        child: Center(
                          child: Text(
                            'Test MBTI',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primaryColor,
                            ),
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: state.remainingSeconds < 60 ? Colors.red.withOpacity(0.1) : AppColors.primaryColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.timer,
                              size: 16,
                              color: state.remainingSeconds < 60 ? Colors.red : AppColors.primaryColor,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              _formatTime(state.remainingSeconds),
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: state.remainingSeconds < 60 ? Colors.red : AppColors.primaryColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (state.isTieBreakerMode)
                          Container(
                            padding: const EdgeInsets.all(12),
                            margin: const EdgeInsets.only(bottom: 16),
                            decoration: BoxDecoration(
                              color: AppColors.accentColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: AppColors.accentColor.withOpacity(0.3),
                              ),
                            ),
                            child: const Text(
                              "Questions supplémentaires pour affiner votre profil.",
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: AppColors.secondaryColor,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: LinearProgressIndicator(
                            value: progress,
                            minHeight: 8,
                            backgroundColor: AppColors.primaryColor.withOpacity(
                              0.15,
                            ),
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              AppColors.secondaryColor,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            TextButton.icon(
                              onPressed: state.canGoBack
                                  ? () => context.read<QuestionBloc>().add(
                                      GoToPreviousQuestion(),
                                    )
                                  : null,
                              icon: Icon(
                                Icons.arrow_back_ios_new,
                                size: 16,
                                color: state.canGoBack
                                    ? AppColors.primaryColor
                                    : AppColors.textSecondary,
                              ),
                              label: Text(
                                "Précédent",
                                style: TextStyle(
                                  color: state.canGoBack
                                      ? AppColors.primaryColor
                                      : AppColors.textSecondary,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.primaryColor.withOpacity(0.05),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                '${state.currentIndex + 1} / ${state.questions.length}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primaryColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const Spacer(),

                            Container(
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: AppColors.white.withOpacity(0.7),
                                borderRadius: BorderRadius.circular(24),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.primaryColor.withOpacity(0.05),
                                    blurRadius: 20,
                                    offset: const Offset(0, 10),
                                  ),
                                ],
                              ),
                              child: Text(
                                question.text,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.textPrimary,
                                  fontFamily: 'PoppinsBold',
                                ),
                              ),
                            ),

                        const Spacer(),
                        Row(
                          children: [
                            Expanded(
                              child: AppButton(
                                onTap: () => context.read<QuestionBloc>().add(
                                  AnswerQuestion(true),
                                ),
                                text: 'Oui',
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: AppButton(
                                onTap: () => context.read<QuestionBloc>().add(
                                  AnswerQuestion(false),
                                ),
                                text: "Non",
                                useGradient: false,
                                backgroundColor: AppColors.white.withOpacity(0.7),
                                textColor: AppColors.primaryColor,
                                borderColor: AppColors.primaryColor.withOpacity(
                                  0.15,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 32),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _saveResult(BuildContext context, QuestionState state, String status) {
    final info = userInfo ?? ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;

    if (info != null) {
      context.read<ResultBloc>().add(
            SaveMbtiResult(
              scores: Map<String, int>.from(state.scores),
              userName: info['userName'] ?? 'Anonyme',
              profession: info['profession'],
              email: info['email'],
              whatsapp: info['whatsapp'],
              cohort: info['cohort'],
              school: info['school'],
              isMastercardScholar: info['isMastercardScholar'] ?? false,
              additionalInfo: info['additionalInfo'],
              status: status,
              userId: 'patient_user',
            ),
          );

      if (status == "completed") {
        Navigator.pushReplacement(
          context,
          //MaterialPageRoute(builder: (context) => const ConfirmationPage()),
          MaterialPageRoute(builder: (context) => const ResultPage()),
        );
      }
    }
  }

  void _showTimeUpDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: const Text('Temps écoulé !'),
        content: const Text(
          'Votre temps de 30 minutes s\'est écroulé. Veuillez contacter votre thérapeute pour la suite.',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pushReplacementNamed(context, '/access');
            },
            child: const Text('Retour à l\'accueil'),
          ),
        ],
      ),
    );
  }
}
