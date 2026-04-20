import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:psycho_app/presentation/pages/dashboard_page.dart';
import 'package:psycho_app/presentation/pages/login_page.dart';
import 'package:psycho_app/presentation/pages/privacy.dart';
import 'package:psycho_app/presentation/pages/result_page.dart';
import 'package:psycho_app/presentation/pages/test_page.dart';
import 'firebase_options.dart';
import 'injection_container.dart' as di;
import 'presentation/blocs/question_bloc.dart';
import 'presentation/blocs/result_bloc.dart';
import 'presentation/pages/splash_screen.dart';
import 'core/theme/app_colors.dart';
import 'presentation/pages/splash_screen.dart';

import 'package:intl/date_symbol_data_local.dart';

import 'presentation/pages/access_code_page.dart';
import 'presentation/pages/user_info_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await initializeDateFormatting('fr_FR', null);
  await di.init();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => di.sl<QuestionBloc>()),
        BlocProvider(create: (_) => di.sl<ResultBloc>()),
      ],
      child: MaterialApp(
        title: 'TP-I',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          fontFamily: 'PoppinsMedium',
          scaffoldBackgroundColor: Colors.transparent,
          primaryColor: AppColors.primaryColor,
          colorScheme: ColorScheme.fromSeed(
            seedColor: AppColors.primaryColor,
            primary: AppColors.primaryColor,
            secondary: AppColors.secondaryColor,
          ),
          appBarTheme: const AppBarTheme(
            backgroundColor: Colors.transparent,
            elevation: 0,
            centerTitle: true,
            titleTextStyle: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 20,
              fontWeight: FontWeight.bold,
              fontFamily: 'PoppinsBold',
            ),
            iconTheme: IconThemeData(color: AppColors.textPrimary),
          ),
        ),
        initialRoute: '/splash',
        routes: {
          '/splash': (context) => const SplashScreen(),
          '/access': (context) => const AccessCodePage(),
          '/info': (context) => const UserInfoPage(),
          '/': (context) => const TestPage(),
          '/result': (context) => const ResultPage(),
          '/login': (context) => const LoginPage(),
          '/dashboard': (context) => const DashboardPage(),
          '/privacy': (context) => const PrivacyPage(),

        },
      ),
    );
  }
}
