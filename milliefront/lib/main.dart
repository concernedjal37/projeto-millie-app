import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:milliefront/widgets/auth_check.dart';
import 'package:provider/provider.dart';
import 'package:milliefront/views/widget_tree.dart';

import 'services/auth_service.dart';

void main() async {
  await WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  runApp(
    MultiProvider(
      providers: [ChangeNotifierProvider(create: (context) => AuthService())],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Millie Arthur',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color.fromARGB(255, 20, 20, 128),
        ),
      ),
      home: AuthCheck(),
    );
  }
}
