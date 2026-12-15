import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:milliefront/Modules/subscription_controller.dart';
import 'package:milliefront/Modules/subscription_page.dart';
import 'package:milliefront/views/pages/historico_pesquisas.dart';
import 'package:milliefront/views/pages/perfil.dart';
import 'package:milliefront/widgets/auth_check.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';
import 'services/auth_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => AuthService()),
        ChangeNotifierProvider(
          create: (context) =>
              SubscriptionController()..startWatchingSubscription(),
        ),
      ],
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
      routes: {
        '/subscription': (context) => const SubscriptionPage(),
        '/Perfil': (context) => const Perfil(),
        '/historico_pesquisas': (context) => const HistoricoDePesquisas(),
      },
    );
  }
}
