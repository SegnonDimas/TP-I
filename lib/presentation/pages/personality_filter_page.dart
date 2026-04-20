import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:psycho_app/presentation/widgets/app_button.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/modern_background.dart';
import '../blocs/result_bloc.dart';
import 'list_person_same_personality.dart';

class PersonalityFilterPage extends StatelessWidget {
  const PersonalityFilterPage({super.key});

  @override
  Widget build(BuildContext context) {
    final List<String> mbtiTypes = [
      "ISTJ", "ISFJ", "INFJ", "INTJ",
      "ISTP", "ISFP", "INFP", "INTP",
      "ESTP", "ESFP", "ENFP", "ENTP",
      "ESTJ", "ESFJ", "ENFJ", "ENTJ"
    ];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Text('Filtrer par personnalité'),
      ),
      body: ModernBackground(
        child: ListView.builder(
          padding: const EdgeInsets.all(20),
          /*gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 15,
            mainAxisSpacing: 15,
            childAspectRatio: 1.5,
          ),*/
          itemCount: mbtiTypes.length,
          itemBuilder: (context, index) {
            final type = mbtiTypes[index];
            return InkWell(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (BuildContext context) => BlocProvider.value(
                      value: context.read<ResultBloc>(),
                      child: ListPersonSamePersonality(type: type),
                    ),
                  ),
                );
              },
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Container(
                  padding: const EdgeInsets.all(1),
                  decoration: BoxDecoration(
                    color: AppColors.white.withOpacity(0.8),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.asset(
                        'assets/images/${type.toLowerCase()}.png',
                        height: 100,
                        width: 100,
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) => Text(
                          type,
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                   Expanded(
                     child: Padding(
                       padding: const EdgeInsets.only(left: 20.0),
                       child: Text(
                          type,
                          style: const TextStyle(fontSize: 30, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                        ),
                     ),
                   ),
                   Image.asset(
                      'assets/images/fleche.png',
                      height: 30,
                      width: 60,
                      //color: AppColors.primaryColor,
                    ),
                  ]

                  ),
                ),
              )
            );
          },
        ),
      ),
    );
  }
}
