import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/modern_background.dart';
import '../blocs/question_bloc.dart';
import '../blocs/result_bloc.dart';
import '../widgets/app_button.dart';
import 'result_page.dart';

class UserInfoPage extends StatefulWidget {
  final bool isMastercardScholar;
  const UserInfoPage({super.key, this.isMastercardScholar = false});

  @override
  State<UserInfoPage> createState() => _UserInfoPageState();
}

class _UserInfoPageState extends State<UserInfoPage> {
  final _nameController = TextEditingController();
  final _professionController = TextEditingController();
  final _emailController = TextEditingController();
  final _whatsappController = TextEditingController();
  final _cohortController = TextEditingController();
  final _schoolController = TextEditingController();
  final _infoController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ModernBackground(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(32.0),
            child: Center(
              child: Container(
                constraints: const BoxConstraints(maxWidth: 400),
                padding: const EdgeInsets.all(24.0),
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
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.person_add_alt_1, size: 60, color: AppColors.secondaryColor),
                      const SizedBox(height: 24),
                      const Text(
                        "Identifiez-vous",
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                          fontFamily: 'PoppinsBold',
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        "Complétez vos informations pour commencer le test.",
                        textAlign: TextAlign.center,
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                      const SizedBox(height: 32),
                      _buildField('Nom et Prénom *', _nameController, Icons.person, true),
                      const SizedBox(height: 16),
                      _buildField('Profession *', _professionController, Icons.work, true),
                      const SizedBox(height: 16),
                      _buildField('Email *', _emailController, Icons.email, true, keyboardType: TextInputType.emailAddress),
                      const SizedBox(height: 16),
                      _buildField('WhatsApp *', _whatsappController, Icons.phone, true, keyboardType: TextInputType.phone),

                      if (widget.isMastercardScholar) ...[
                        const SizedBox(height: 16),
                        _buildField('Cohorte *', _cohortController, Icons.group, true),
                        const SizedBox(height: 16),
                        _buildField('École', _schoolController, Icons.school, false),
                      ],

                      const SizedBox(height: 16),
                      _buildField('Autres informations', _infoController, Icons.info, false, maxLines: 2),
                      const SizedBox(height: 32),
                      AppButton(
                        onTap: () {
                          if ( _formKey.currentState!.validate()) {
                            // We will pass the user info to the test page or store it in a temporary place
                            // For now, let's navigate to TestPage and pass the info
                            Navigator.pushReplacementNamed(
                              context,
                              '/',
                              arguments: {
                                'userName': _nameController.text.trim(),
                                'profession': _professionController.text.trim(),
                                'email': _emailController.text.trim(),
                                'whatsapp': _whatsappController.text.trim(),
                                'cohort': _cohortController.text.trim(),
                                'school': _schoolController.text.trim(),
                                'additionalInfo': _infoController.text.trim(),
                                'isMastercardScholar': widget.isMastercardScholar,
                              },
                            );
                          }
                        },
                        text: "Commencer le test",
                      ),
                      const SizedBox(height: 16),

                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildField(String label, TextEditingController controller, IconData icon, bool required, {int maxLines = 1, TextInputType? keyboardType}) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(fontSize: 12),
        filled: true,
        fillColor: AppColors.white,
        prefixIcon: Icon(icon, color: AppColors.secondaryColor),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide(color: AppColors.primaryColor.withOpacity(0.1)),
        ),
      ),
      keyboardType: keyboardType??= TextInputType.text,
      //autovalidateMode: AutovalidateMode.onUserInteraction,
      validator: required ? (value) {
        if (value == null || value.trim().isEmpty) {
          return 'Ce champ est obligatoire';
        }
        return null;
      } : null,
    );
  }
}
