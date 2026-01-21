import 'package:flutter/material.dart';
import 'package:grocery_manager/auth_gate.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://yyiovwlkltpmjwhgbjiq.supabase.co',      
    anonKey: 'sb_publishable_rNB0Z0K4V7qyMF3gqC-fqg_DrD_HVT3',
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Grocery Manager',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.light(),
      home: const AuthGate(),
    );
  }
}
