import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:kashly/pages/login.dart';
import 'package:kashly/pages/register_page.dart';
import 'package:kashly/pages/main_dashboard_page.dart';
import 'package:kashly/constants/colors.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:kashly/components/transaction_history.dart';
import 'package:kashly/pages/forgot_password_page.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const KashlyApp());
}

/// We wrap KashlyApp in a StatefulWidget so that we can expose a
/// method for changing the ThemeMode at runtime.
class KashlyApp extends StatefulWidget {
  const KashlyApp({super.key});

  @override
  State<KashlyApp> createState() => _KashlyAppState();

  /// A convenience method to obtain the nearest _KashlyAppState
  /// so that child widgets can call setThemeMode(...)
  static _KashlyAppState? of(BuildContext context) {
    return context.findAncestorStateOfType<_KashlyAppState>();
  }
}

class _KashlyAppState extends State<KashlyApp> {
  ThemeMode _themeMode = ThemeMode.system;

  void setThemeMode(ThemeMode mode) {
    setState(() {
      _themeMode = mode;
    });
  }

  @override
  void initState() {
    super.initState();
    // Automatically navigate based on auth state
    FirebaseAuth.instance.authStateChanges().listen((user) {
      if (user == null) {
        // Not logged in → show login
        Navigator.pushReplacementNamed(context, '/login');
      } else {
        // Logged in → go to main dashboard
        Navigator.pushReplacementNamed(context, '/mainDashboard');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kashly',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: generateMaterialColor(kPrimaryColor),
        appBarTheme: const AppBarTheme(
          backgroundColor: kPrimaryColor,
          titleTextStyle: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
          iconTheme: IconThemeData(color: Colors.white),
        ),
        useMaterial3: true,
      ),
      darkTheme: ThemeData.dark().copyWith(
        useMaterial3: true,
        appBarTheme: const AppBarTheme(
          backgroundColor: kPrimaryColor,
          titleTextStyle: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
          iconTheme: IconThemeData(color: Colors.white),
        ),
      ),
      themeMode: _themeMode, // use the state‐managed ThemeMode
      home: const LoginPage(),
      routes: {
        '/login': (ctx) => const LoginPage(),
        '/register': (ctx) => const RegisterPage(),
        '/mainDashboard': (ctx) => MainDashboardPage(),
        '/transactionsHistory': (ctx) => TransactionHistoryPage(),
        '/forgotPassword': (ctx) => const ForgotPasswordPage(),
      },
    );
  }
}
