import 'package:flutter/material.dart';
import 'package:milliefront/views/widget_tree.dart';
import 'package:provider/provider.dart';
import 'package:milliefront/services/auth_service.dart';
import 'package:milliefront/views/pages/login_page.dart';

class AuthCheck extends StatefulWidget {
  AuthCheck({Key? key}) : super(key: key);

  @override
  State<AuthCheck> createState() => _AuthCheckState();
}

class _AuthCheckState extends State<AuthCheck> {
  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthService>();

    if (auth.isLoading)
      return Loading();
    else if (auth.usuario == null)
      return LoginPage();
    else
      return WidgetTree();
  }

  Loading() {
    return Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}
