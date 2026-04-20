import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:psycho_app/core/services/pdf_service.dart';
import 'package:psycho_app/presentation/pages/edit_user_page.dart';
import 'package:psycho_app/presentation/pages/personality_detail_page.dart';
import 'package:psycho_app/presentation/pages/personality_filter_page.dart';
import 'package:psycho_app/presentation/utils/patient_utils.dart';
import 'package:psycho_app/presentation/widgets/app_button.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/modern_background.dart';
import '../../injection_container.dart';
import '../blocs/result_bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'personality_list_page.dart';
import 'package:intl/intl.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage>
    with SingleTickerProviderStateMixin {
  final _searchController = TextEditingController();
  late TabController _tabController;
  bool isExpanded = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<ResultBloc>()..add(LoadAllResults()),
      child: Scaffold(
        appBar: AppBar(
          foregroundColor: AppColors.white,
          backgroundColor: AppColors.primaryColor,
          title: const Text('Espace Thérapeute', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.white)),
          actions: [
            Padding(
              padding: const EdgeInsets.all(4.0),
              child: FloatingActionButton(
                backgroundColor: AppColors.white,
                child: Icon(Icons.vpn_key, color: AppColors.primaryColor),
                tooltip: 'Générer un code',
                onPressed: () => PatientUtils.showGenerateCodeDialog(context),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(4.0),
              child: FloatingActionButton(
                backgroundColor: AppColors.white,
                child: Icon(Icons.filter_list, color: AppColors.primaryColor),
                tooltip: 'Filtrer par type',
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => BlocProvider.value(
                        value: context.read<ResultBloc>(),
                        child: const PersonalityFilterPage(),
                      ),
                    ),
                  );
                },
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(4.0),
              child: FloatingActionButton(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                child: const Icon(Icons.logout,),
                tooltip: 'Se déconnecter',
                onPressed: () => PatientUtils.showLogoutDialog(context),
              ),
            ),

            SizedBox(width: 16),
          ],
          bottom: TabBar(
            controller: _tabController,
            indicatorColor: AppColors.accentColor,
            labelColor: AppColors.primaryColor,
            indicator: BoxDecoration(
              borderRadius: BorderRadius.circular(0),
              color: Colors.white,
            ),
            indicatorSize: TabBarIndicatorSize.tab,
            unselectedLabelColor: AppColors.white.withOpacity(0.7),
            tabs: const [
              Tab(text: "Patients", icon: Icon(Icons.people),
              ),
              Tab(text: "Bibliothèque", icon: Icon(Icons.library_books)),
            ],
          ),
        ),
        body: ModernBackground(
          child: Center(
            child: Container(
              constraints: const BoxConstraints(maxWidth: 1500),
              padding: const EdgeInsets.all(24.0),
              child: TabBarView(
                controller: _tabController,
                children: [
                  PatientUtils.buildPatientsList(_searchController, context),
                  const PersonalityListPage(),
                ],
              ),
            ),
          ),
        ),

        floatingActionButton: AppButton(
          width: 100,
          text: 'Générer Code',
          onTap: () => PatientUtils.showGenerateCodeDialog(context),
        ),
      ),
    );
  }
}
