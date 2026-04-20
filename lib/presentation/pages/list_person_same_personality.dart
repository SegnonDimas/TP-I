import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:psycho_app/core/widgets/modern_background.dart';
import 'package:psycho_app/presentation/pages/dashboard_page.dart';

import '../../core/theme/app_colors.dart';
import '../blocs/result_bloc.dart';
import '../utils/patient_utils.dart';

class ListPersonSamePersonality extends StatefulWidget {
  String type;
   ListPersonSamePersonality({super.key, required this.type});

  @override
  State<ListPersonSamePersonality> createState() => _ListPersonSamePersonalityState();
}

class _ListPersonSamePersonalityState extends State<ListPersonSamePersonality> {
  @override
  void initState() {
    super.initState();
    // Dispatch filter event on init
    context.read<ResultBloc>().add(FilterByPersonality(widget.type));
  }

  @override
  Widget build(BuildContext context) {
    return ModernBackground(
      child: Scaffold(
       // backgroundColor: AppColors.white.withOpacity(0.9),
        appBar: AppBar(
           // backgroundColor: Colors.white.withOpacity(0.9),

          title: Text('Patients de type ${widget.type}'),
        ),
        body : Column(
          children: [
            Image.asset(
              'assets/images/${widget.type.toLowerCase()}${widget.type}.png',
              //height: MediaQuery.of(context).size.height * 0.35,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) =>
              const Icon(Icons.person, size: 150, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: BlocBuilder<ResultBloc, ResultState>(
                builder: (context, state) {
                  if (state is ResultLoading) {
                    return const Center(child: CircularProgressIndicator(color: AppColors.primaryColor));
                  }
                  if (state is ResultsLoaded) {
                    if (state.results.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.person_off, size: 80, color: AppColors.textSecondary.withOpacity(0.5)),
                            const SizedBox(height: 16),
                            Text(
                              "Aucun patient trouvé pour le type ${widget.type}",
                              style: const TextStyle(fontSize: 16, color: AppColors.textSecondary),
                            ),
                          ],
                        ),
                      );
                    }
                    return ListView.builder(
                      padding: const EdgeInsets.only(bottom: 24),
                      itemCount: state.results.length,
                      itemBuilder: (context, index) {
                        final result = state.results[index];
                        return PatientUtils.buildPatientCard(context, result);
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
        )
      ),
    );
  }
}