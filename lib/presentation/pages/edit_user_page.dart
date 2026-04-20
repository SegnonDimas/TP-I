import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/modern_background.dart';
import '../../domain/entities/result.dart';
import '../blocs/result_bloc.dart';
import '../widgets/app_button.dart';

class EditUserPage extends StatefulWidget {
  final Result result;
  const EditUserPage({super.key, required this.result});

  @override
  State<EditUserPage> createState() => _EditUserPageState();
}

class _EditUserPageState extends State<EditUserPage> {
  late TextEditingController _nameController;
  late TextEditingController _professionController;
  late TextEditingController _emailController;
  late TextEditingController _whatsappController;
  late TextEditingController _cohortController;
  late TextEditingController _schoolController;
  late TextEditingController _infoController;
  late bool _isMastercardScholar;
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.result.userName);
    _professionController = TextEditingController(text: widget.result.profession);
    _emailController = TextEditingController(text: widget.result.email);
    _whatsappController = TextEditingController(text: widget.result.whatsapp);
    _cohortController = TextEditingController(text: widget.result.cohort);
    _schoolController = TextEditingController(text: widget.result.school);
    _infoController = TextEditingController(text: widget.result.additionalInfo);
    _isMastercardScholar = widget.result.isMastercardScholar;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _professionController.dispose();
    _emailController.dispose();
    _whatsappController.dispose();
    _cohortController.dispose();
    _schoolController.dispose();
    _infoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Modifier le patient')),
      body: ModernBackground(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.white.withOpacity(0.9),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  _buildField('Nom et Prénom', _nameController, Icons.person, true),
                  const SizedBox(height: 16),
                  _buildField('WhatsApp', _whatsappController, Icons.phone, false),
                  const SizedBox(height: 16),
                  _buildField('Email', _emailController, Icons.email, false),
                  const SizedBox(height: 16),
                  _buildField('Profession', _professionController, Icons.work, false),
                  const SizedBox(height: 16),
                  _buildField('Cohorte', _cohortController, Icons.group, false),
                  const SizedBox(height: 16),
                  _buildField('École', _schoolController, Icons.school, false),
                  const SizedBox(height: 16),
                  SwitchListTile(
                    title: const Text('Boursier Mastercard'),
                    value: _isMastercardScholar,
                    onChanged: (val) => setState(() => _isMastercardScholar = val),
                    activeColor: AppColors.primaryColor,
                  ),
                  const SizedBox(height: 16),
                  _buildField('Informations complémentaires', _infoController, Icons.info, false, maxLines: 3),
                  const SizedBox(height: 32),
                  AppButton(
                    onTap: () {
                      if (_formKey.currentState!.validate()) {
                        final updated = Result(
                          id: widget.result.id,
                          userId: widget.result.userId,
                          userName: _nameController.text.trim(),
                          profession: _professionController.text.trim(),
                          email: _emailController.text.trim(),
                          whatsapp: _whatsappController.text.trim(),
                          cohort: _cohortController.text.trim(),
                          school: _schoolController.text.trim(),
                          isMastercardScholar: _isMastercardScholar,
                          status: widget.result.status,
                          additionalInfo: _infoController.text.trim(),
                          scores: widget.result.scores,
                          mbtiType: widget.result.mbtiType,
                          code: widget.result.code,
                          date: widget.result.date,
                        );
                        context.read<ResultBloc>().add(UpdateResultEvent(updated));
                        Navigator.pop(context);
                      }
                    },
                    text: 'Enregistrer les modifications',
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildField(String label, TextEditingController controller, IconData icon, bool required, {int maxLines = 1}) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: AppColors.secondaryColor),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
      ),
      validator: required ? (v) => v!.isEmpty ? 'Requis' : null : null,
    );
  }
}
