import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:psycho_app/core/theme/app_colors.dart';
import 'package:psycho_app/core/widgets/modern_background.dart';
import 'package:psycho_app/presentation/widgets/app_button.dart';
import '../../injection_container.dart';
import '../../domain/repositories/mbti_repository.dart';
import 'privacy.dart';
import 'user_info_page.dart';

class AccessCodePage extends StatefulWidget {
  const AccessCodePage({super.key});

  @override
  State<AccessCodePage> createState() => _AccessCodePageState();
}

class _AccessCodePageState extends State<AccessCodePage> {
  final _codeController = TextEditingController();
  bool _isLoading = false;
  bool _privacyAccepted = false;
  String? _error;

  void _validateCode() async {
    if (!_privacyAccepted) {
      setState(() => _error = "Veuillez accepter la politique de confidentialité.");
      return;
    }

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final repository = sl<MbtiRepository>();
      final accessCode = await repository.validateAccessCode(_codeController.text);

      if (accessCode != null) {
        if (mounted) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => UserInfoPage(
                isMastercardScholar: accessCode.isMastercardScholar,
              ),
            ),
          );
        }
      } else {
        setState(() => _error = "Code invalide ou déjà utilisé.");
      }
    } catch (e) {
      setState(() => _error = "Une erreur est survenue.");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ModernBackground(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: SingleChildScrollView(
            child: Center(
              child: Container(
                constraints: const BoxConstraints(maxWidth: 400),
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 120),
                    const Icon(Icons.lock_outline, size: 80, color: AppColors.primaryColor),
                    const SizedBox(height: 24),
                    const Text(
                      'Accès au Test',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: AppColors.primaryColor),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Veuillez entrer le code d\'accès fourni par votre thérapeute.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 32),
                    TextField(
                      controller: _codeController,
                      decoration: InputDecoration(
                        hintText: 'Code d\'accès (ex: ABC12345)',
                        errorText: _error,
                        filled: true,
                        fillColor: Colors.white.withOpacity(0.7),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.lerp(BorderSide.none, BorderSide(color: AppColors.primaryColor.withOpacity(0.01)), 0.5)),
                        prefixIcon: const Icon(Icons.key, color: AppColors.accentColor),
                      ),
                      textCapitalization: TextCapitalization.characters,
                    ),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        SizedBox(
                          height: 24,
                          width: 24,
                          child: Checkbox(
                            value: _privacyAccepted,
                            activeColor: AppColors.primaryColor,
                            onChanged: (val) => setState(() => _privacyAccepted = val ?? false),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: GestureDetector(
                            onTap: () => Navigator.pushNamed(context, '/privacy'),
                            child: const Text.rich(
                              TextSpan(
                                text: "J'accepte la ",
                                style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
                                children: [
                                  TextSpan(
                                    text: "politique de confidentialité",
                                    style: TextStyle(
                                      color: AppColors.primaryColor,
                                      fontWeight: FontWeight.bold,
                                      decoration: TextDecoration.underline,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    AppButton(
                      onTap: (_isLoading) ? () {} : _validateCode,
                      text: _isLoading ? 'Validation...' : 'Valider',
                    ),
                    const SizedBox(height: 16),
                    TextButton(
                      onPressed: () => Navigator.pushNamed(context, '/login'),
                      child: const Text('Espace Thérapeute', style: TextStyle(color: AppColors.textSecondary)),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
