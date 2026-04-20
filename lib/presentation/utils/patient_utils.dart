


import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:psycho_app/presentation/widgets/app_button.dart';

import '../../core/services/pdf_service.dart';
import '../../core/theme/app_colors.dart';
import '../../injection_container.dart';
import '../blocs/result_bloc.dart';
import '../pages/edit_user_page.dart';
import '../pages/personality_detail_page.dart';
import 'package:flutter/services.dart';

class PatientUtils {

static  void performSearch(BuildContext context, String value) {
    if (value.trim().isEmpty) {
      context.read<ResultBloc>().add(LoadAllResults());
    } else {
      context.read<ResultBloc>().add(SearchResults(value.trim()));
    }
  }

static  Widget buildEmptyState(String searchText) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search_off, size: 80, color: AppColors.textSecondary.withOpacity(0.5)),
          const SizedBox(height: 16),
          Text(
            searchText.isNotEmpty
                ? 'Aucun patient trouvé pour ce code.'
                : 'Aucun résultat trouvé.',
            style: const TextStyle(fontSize: 16, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }

  static Widget buildPatientCard(BuildContext context, dynamic result) {
    final bool isIncomplete = result.status == "incomplete";

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: isIncomplete ? Colors.orange.withOpacity(0.05) : AppColors.white.withOpacity(0.8),
        borderRadius: BorderRadius.circular(20),
        border: isIncomplete ? Border.all(color: Colors.orange.withOpacity(0.3)) : null,
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryColor.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: CircleAvatar(
          radius: 25,
          backgroundColor: isIncomplete ? Colors.orange : AppColors.primaryColor,
          child: Text(
            result.userName.isNotEmpty ? result.userName.substring(0, 1).toUpperCase() : "?",
            style: const TextStyle(color: AppColors.white, fontWeight: FontWeight.bold),
          ),
        ),
        title: Row(
          children: [
            Expanded(
              child: Text(
                result.userName,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.textPrimary),
              ),
            ),
            if (isIncomplete)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.orange,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Text(
                  'INCOMPLET',
                  style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                ),
              ),
          ],
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text('Type: ${result.mbtiType}', style: const TextStyle(color: AppColors.accentColor, fontWeight: FontWeight.w600)),
            Text('Code: ${result.code}', style: const TextStyle(fontSize: 12)),
            if (result.whatsapp != null && result.whatsapp!.isNotEmpty)
              Text('WhatsApp: ${result.whatsapp}', style: const TextStyle(fontSize: 12)),
            Text('Date: ${result.date.toString().substring(0, 10)}  Heure: ${result.date.toString().substring(11, 16)}', style: const TextStyle(fontSize: 10)),
          ],
        ),
        trailing: PopupMenuButton(
          icon: const Icon(Icons.more_vert),
          onSelected: (value) {
            if (value == 'edit') {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (ctx) => BlocProvider.value(
                    value: context.read<ResultBloc>(),
                    child: EditUserPage(result: result),
                  ),
                ),
              );
            } else if (value == 'delete') {
              showDeleteConfirm(context, result.id);
            } else if (value == 'pdf') {
              PdfService.generateUserPdf(result);
            }
          },
          itemBuilder: (context) => [
            const PopupMenuItem(value: 'pdf', child: ListTile(leading: Icon(Icons.picture_as_pdf), title: Text('Export PDF'))),
            const PopupMenuItem(value: 'edit', child: ListTile(leading: Icon(Icons.edit), title: Text('Modifier'))),
            const PopupMenuItem(value: 'delete', child: ListTile(leading: Icon(Icons.delete, color: Colors.red), title: Text('Supprimer'))),
          ],
        ),
        onTap: () => showPatientDetails(context, result),
      ),
    );
  }

static  void showPatientDetails(BuildContext context, dynamic result) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(result.userName, style: const TextStyle(fontWeight: FontWeight.bold)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              buildDetailItem('Profil MBTI', result.mbtiType, isHeader: true),
              const SizedBox(height: 12),
              if (result.isMastercardScholar)
                Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.amber.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.orange),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.star, color: Colors.orange, size: 16),
                      SizedBox(width: 4),
                      Text('Boursier Mastercard', style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              if (result.profession != null && result.profession!.isNotEmpty)
                buildDetailItem('Profession', result.profession!),
              if (result.email != null && result.email!.isNotEmpty)
                buildDetailItem('Email', result.email!),
              if (result.whatsapp != null && result.whatsapp!.isNotEmpty)
                buildDetailItem('WhatsApp', result.whatsapp!),
              if (result.cohort != null && result.cohort!.isNotEmpty)
                buildDetailItem('Cohorte', result.cohort!),
              if (result.school != null && result.school!.isNotEmpty)
                buildDetailItem('École', result.school!),
              const SizedBox(height: 16),
              const Text('Scores par dimension :', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
              const SizedBox(height: 8),
              ...result.scores.entries.map((e) => buildScoreBar(e.key, e.value)).toList(),
              if (result.additionalInfo != null && result.additionalInfo!.isNotEmpty) ...[
                const SizedBox(height: 16),
                const Text('Informations supplémentaires :', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
                Text(result.additionalInfo!),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fermer', style: TextStyle(color: AppColors.textSecondary)),
          ),
          AppButton(
            width: MediaQuery.of(context).size.width * 0.4,
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => PersonalityDetailPage(mbtiType: result.mbtiType)),
              );
            },
           text:'Détails Type'),

        ],
      ),
    );
  }

static  void showDeleteConfirm(BuildContext context, String id) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirmer la suppression'),
        content: const Text('Voulez-vous vraiment supprimer ce patient ?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Annuler')),
          TextButton(
            onPressed: () {
              context.read<ResultBloc>().add(DeleteResultEvent(id));
              Navigator.pop(ctx);
            },
            child: const Text('Supprimer', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  static void showGenerateCodeDialog(BuildContext context) {
    bool isMastercard = false;
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => BlocListener<ResultBloc, ResultState>(
          listener: (context, state) {
            if (state is AccessCodeGenerated) {
              Navigator.pop(context); // Close selection dialog
              _showCodeResultDialog(context, state.code);
            }
          },
          child: AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
            title: const Text("Générer un Code d'Accès", style: TextStyle(fontWeight: FontWeight.bold)),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text("Ce code permettra à un patient de passer le test une seule fois."),
                const SizedBox(height: 20),
                SwitchListTile(
                  title: const Text("Boursier Mastercard ?"),
                  value: isMastercard,
                  onChanged: (val) => setState(() => isMastercard = val),
                  activeColor: AppColors.primaryColor,
                ),
              ],
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context), child: const Text('Annuler')),
              AppButton(
                width: MediaQuery.of(context).size.width * 0.4,

                onTap: () {
                  context.read<ResultBloc>().add(GenerateAccessCodeEvent(isMastercard));
                },
              text: 'Générer',
              ),
            ],
          ),
        ),
      ),
    );
  }

  static void _showCodeResultDialog(BuildContext context, String code) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text("Code Généré", style: TextStyle(fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text("Voici le code d'accès pour le patient :"),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.primaryColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.primaryColor),
              ),
              child: SelectableText(
                code,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                  color: AppColors.primaryColor,
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              "Copiez ce code et envoyez-le au patient.",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fermer'),
          ),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryColor,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () {
              Clipboard.setData(ClipboardData(text: code));
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Code copié dans le presse-papier !')),
              );
            },
            icon: const Icon(Icons.copy, size: 18, color: AppColors.white),
            label: const Text('Copier', style: TextStyle(color: AppColors.white)),
          ),
        ],
      ),
    );
  }

static  void showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text("Déconnexion", style: TextStyle(fontWeight: FontWeight.bold)),
        content: const Text("Voulez-vous vraiment vous déconnecter ?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Fermer')),
          AppButton(
            width: MediaQuery.of(context).size.width * 0.4,
            onTap: () async {
              Navigator.pop(context);
              await sl<FirebaseAuth>().signOut();
              if (context.mounted) Navigator.pushNamedAndRemoveUntil(context, '/access', (route) => false);
            },
            text: 'Se déconnecter',
          ),
        ],
      ),
    );
  }

static  Widget buildDetailItem(String label, String value, {bool isHeader = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
        Text(value, style: TextStyle(fontSize: isHeader ? 20 : 16, fontWeight: FontWeight.bold, color: AppColors.primaryColor)),
      ],
    );
  }

static  Widget buildScoreBar(String label, int score) {

  Color? getColor(String letter) {
    switch (letter) {
      case 'E': return Colors.orange;
      case 'I': return Colors.lightBlueAccent;
      case 'S': return Colors.green[700];
      case 'N': return Colors.yellow;
      case 'T': return Colors.blue[800];
      case 'F': return Colors.red;
      case 'J': return Colors.purple;
      case 'P': return Colors.lightGreen[500];
      default: return Colors.grey;
  }}

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          SizedBox(width: 20, child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold))),
          const SizedBox(width: 12),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: score / 15,
                backgroundColor: AppColors.primaryColor.withOpacity(0.05),
                valueColor: AlwaysStoppedAnimation<Color>(getColor(label) ?? AppColors.primaryColor),
                minHeight: 8,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text(score.toString(), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  static String _getGroupTitle(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final itemDate = DateTime(date.year, date.month, date.day);

    if (itemDate == today) return "Aujourd’hui";
    if (itemDate == yesterday) return "Hier";
    return DateFormat('dd MMMM yyyy', 'fr_FR').format(date);
  }

  static Widget buildPatientsList(TextEditingController controller, BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.white.withOpacity(0.9),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primaryColor.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: TextField(
              controller: controller,
              decoration: const InputDecoration(
                hintText: 'Rechercher par nom ou code...',
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                prefixIcon: Icon(Icons.search, color: AppColors.accentColor),
              ),
              onChanged: (value) => performSearch(context, value),
            ),
          ),
        ),
        Expanded(
          child: BlocBuilder<ResultBloc, ResultState>(
            builder: (context, state) {
              if (state is ResultLoading) {
                return const Center(child: CircularProgressIndicator(color: AppColors.primaryColor));
              }
              if (state is ResultsLoaded) {
                if (state.results.isEmpty) {
                  return buildEmptyState(controller.text);
                }

                // Grouping logic
                final grouped = <String, List<dynamic>>{};
                for (var result in state.results) {
                  final title = _getGroupTitle(result.date);
                  grouped.putIfAbsent(title, () => []).add(result);
                }

                final groupTitles = grouped.keys.toList();

                return ListView.builder(
                  padding: const EdgeInsets.only(bottom: 24),
                  itemCount: groupTitles.length,
                  itemBuilder: (context, index) {
                    final title = groupTitles[index];
                    final results = grouped[title]!;

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(height: 40,

                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Flexible(
                                flex: 1,
                                child: Container(
                                  color: AppColors.primaryColor.withOpacity(0.2),
                                  height: 2,
                                  //width: 100,
                                ),
                              ),
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Center(
                                    child: GestureDetector(
                                      child: Text(
                                        title,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w900,
                                          color: AppColors.primaryColor,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              Flexible(
                                flex: 1,
                                child: Container(
                                  color: AppColors.primaryColor.withOpacity(0.2),
                                  height: 2,
                                  //width: 100,
                                ),
                              )

                              ],
                          ),
                        ),

                        ExpansionTile(
                          initiallyExpanded: true,
                          title: Text(""),

                        children: results.map((r) => buildPatientCard(context, r)).toList(),
                    ),



                        //...results.map((r) => buildPatientCard(context, r)),
                        //const SizedBox(height: 16),
                      ],
                    );
                  },
                );
              }
              if (state is ResultError) {
                return Center(child: Text('Erreur: ${state.message}'));
              }
              return const SizedBox.shrink();
            },
          ),
        ),
      ],
    );
  }

}
