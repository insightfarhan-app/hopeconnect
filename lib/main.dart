import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:hopeconnect/Firebase/auth_wrapper.dart';
import 'package:hopeconnect/support-Pages/notification_service.dart';
import 'package:provider/provider.dart';
import 'package:hopeconnect/Firebase/google_signin_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  await NotificationService.initialize();

  runApp(const HopeConnectApp());
}

class HopeConnectApp extends StatelessWidget {
  const HopeConnectApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => GoogleSignInProvider()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          primaryColor: const Color(0xFFE53935),
          colorScheme: ColorScheme.fromSwatch().copyWith(
            primary: const Color(0xFFE53935),
            secondary: const Color(0xFF43A047),
          ),
          scaffoldBackgroundColor: const Color(0xFFF9FAFB),
        ),
        home: const AuthWrapper(),
      ),
    );
  }
}
