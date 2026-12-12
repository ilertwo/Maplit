import 'dart:ui';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'config/app_config.dart';
import 'data/repositories/auth_repository.dart';
import 'data/repositories/loan_repository.dart';
import 'data/repositories/storage_repository.dart';
import 'data/storage/settings_storage.dart';
import 'firebase_options.dart';
import 'providers/auth_provider.dart';
import 'providers/loan_provider.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  await Supabase.initialize(
    url: 'https://yjencwzzkdikawjpvtsn.supabase.co',
    anonKey: 'sb_publishable_4HTuME8I_1V7FXWBj--LVQ_blvZQoZ9',
  );

  FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;
  PlatformDispatcher.instance.onError = (error, stack) {
    FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
    return true;
  };

  final prefs = await SharedPreferences.getInstance();
  final storage = SettingsStorage(prefs);
  final loanRepo = LoanRepository();
  final storageRepo = StorageRepository();

  runApp(
    MultiProvider(
      providers: [
        Provider<SettingsStorage>.value(value: storage),
        Provider<LoanRepository>.value(value: loanRepo),
        Provider<StorageRepository>.value(value: storageRepo),
        ChangeNotifierProvider<AuthProvider>(
          create: (_) => AuthProvider(AuthRepository(), storageRepo),
        ),
        ChangeNotifierProxyProvider<AuthProvider, LoanProvider>(
          create: (_) => LoanProvider(storage, loanRepo, storageRepo),
          update: (_, auth, loans) => loans!..bindUser(auth.user?.uid),
        ),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConfig.isDev ? 'Maplit Dev' : 'Maplit',
      debugShowCheckedModeBanner: false,
      builder: (context, child) {
        if (!AppConfig.isDev) return child!;
        return Banner(
          message: 'DEV',
          location: BannerLocation.topEnd,
          child: child!,
        );
      },
      navigatorObservers: [
        FirebaseAnalyticsObserver(analytics: FirebaseAnalytics.instance),
      ],
      home: Consumer<AuthProvider>(
        builder: (context, auth, _) =>
        auth.isLoggedIn ? const HomeScreen() : const LoginScreen(),
      ),
    );
  }
}