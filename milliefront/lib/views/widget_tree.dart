import 'package:flutter/material.dart';
import 'package:milliefront/data/notifiers.dart';
import 'package:milliefront/views/pages/historico_de_promocoes.dart';
import 'package:milliefront/views/pages/home_page.dart';
import 'package:milliefront/views/pages/notificacoes.dart';
import 'package:milliefront/views/pages/perfil_config.dart';
import 'package:milliefront/views/pages/login_page.dart';
import 'package:milliefront/views/pages/perfil.dart';
import 'package:milliefront/views/pages/configuracoes.dart';
import 'package:milliefront/views/pages/promocao.dart';
import 'package:milliefront/views/pages/cotacao.dart';
import 'package:milliefront/views/pages/voos.dart';
import 'package:milliefront/Modules/subscription_page.dart';
import 'package:milliefront/views/widgets/navbar_widget.dart';

List<Widget> pages = [
  HomePage(),
  Voos(),
  Promocao(),
  Cotacao(),
  LoginPage(),
  Perfil(),
  Configuracoes(),
  PerfilConfig(),
  Notificacoes(),
  HistoricoDePromocoes(),
  SubscriptionPage(),
];

class WidgetTree extends StatelessWidget {
  const WidgetTree({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      drawer: Drawer(
        child: Column(
          children: [
            DrawerHeader(child: Text('Millie')),
            ListTile(
              leading: Icon(Icons.login),
              title: Text('Login'),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => LoginPage()),
                );
              },
            ),
            ListTile(
              leading: Icon(Icons.workspace_premium),
              title: Text('Planos de Assinatura'),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/subscription');
              },
            ),
            ListTile(
              leading: Icon(Icons.settings),
              title: Text('Configurações'),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => Perfil()),
                );
              },
            ),
            /*ListTile(
              leading: Icon(Icons.settings),
              title: Text('Configurações'),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => Configuracoes()),
                );
              },
            ),*/
          ],
        ),
      ),
      body: ValueListenableBuilder(
        valueListenable: selectedPageNotifier,
        builder: (context, selectedPage, child) {
          return pages.elementAt(selectedPage);
        },
      ),
      bottomNavigationBar: NavbarWidget(),
    );
  }
}
