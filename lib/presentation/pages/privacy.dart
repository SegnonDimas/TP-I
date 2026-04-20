import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/modern_background.dart';
import '../widgets/app_text.dart';

class PrivacyPage extends StatelessWidget {
  const PrivacyPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Confidentialité'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ModernBackground(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.white.withOpacity(0.9),
              borderRadius: BorderRadius.circular(30),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primaryColor.withOpacity(0.05),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Column(
                    children: [
                      const Icon(Icons.security, size: 60, color: AppColors.primaryColor),
                      const SizedBox(height: 16),
                      AppText(
                        text: 'Politique de confidentialité',
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryColor,
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Application TP-I',
                        style: TextStyle(color: AppColors.textSecondary, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
                _buildSection('1. Introduction', 
                  'La présente politique de confidentialité décrit la manière dont les informations personnelles des utilisateurs sont collectées, utilisées et protégées dans le cadre de l’utilisation de l’application TP-I.\n\nCette application a pour objectif de permettre aux utilisateurs de réaliser des tests de personnalité de type MBTI sous la supervision d’un professionnel (thérapeute).'),
                _buildSection('2. Données collectées', 
                  'Dans le cadre de l’utilisation de l’application, les informations suivantes peuvent être collectées :\n\n• Nom, prénom, profession, email, WhatsApp (obligatoires).\n• Cohorte, établissement (optionnels).\n• Réponses au test, résultats MBTI, codes d’accès, date et heure du test.'),
                _buildSection('3. Finalité de la collecte', 
                  'Les données collectées sont utilisées uniquement pour :\n\n• Permettre la réalisation du test de personnalité.\n• Fournir les résultats au thérapeute.\n• Assurer le suivi des patients et générer des rapports PDF.'),
                _buildSection('4. Accès aux données', 
                  'Les données sont accessibles uniquement au thérapeute responsable et à l’utilisateur (de manière limitée via son code). Les résultats détaillés ne sont pas affichés directement à l’utilisateur afin de garantir un accompagnement professionnel.'),
                _buildSection('5. Confidentialité et sécurité', 
                  'Nous utilisons Firebase pour un stockage sécurisé avec un accès restreint. Bien que nous mettions en œuvre des mesures de sécurité appropriées, aucun système n’est totalement infaillible.'),
                _buildSection('6. Conservation des données', 
                  'Les données sont conservées aussi longtemps que nécessaire pour le suivi professionnel du patient. Elles peuvent être supprimées à la demande.'),
                _buildSection('7. Partage des données', 
                  'Les données personnelles ne sont JAMAIS vendues. Elles sont partagées uniquement avec le thérapeute responsable ou en cas d’obligation légale.'),
                _buildSection('8. Droits des utilisateurs', 
                  'Vous disposez d’un droit d’accès, de rectification, de suppression et d’opposition concernant vos données.'),
                _buildSection('12. Contact', 
                  '📧 Email : oscar.zohoungbogbo02@gmail.com\n📍 Organisation : Équipe de développement de TP-I'),
                const SizedBox(height: 20),
                const Divider(),
                const SizedBox(height: 20),
                const Text(
                  'En utilisant cette application, vous reconnaissez avoir lu et accepté la présente politique de confidentialité.',
                  style: TextStyle(fontStyle: FontStyle.italic, color: AppColors.textSecondary, fontSize: 13),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSection(String title, String content) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.secondaryColor,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            content,
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.textPrimary,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
