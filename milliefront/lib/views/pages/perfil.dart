import 'package:flutter/material.dart';
import 'package:milliefront/Modules/subscription_controller.dart';
import 'package:milliefront/Modules/subscription_page.dart';
import 'package:milliefront/services/auth_service.dart';
import 'package:milliefront/views/pages/historico_pesquisas.dart';
import 'package:milliefront/views/pages/notificacoes.dart';
import 'package:milliefront/views/widget_tree.dart';
import 'package:provider/provider.dart';

class Perfil extends StatefulWidget {
  const Perfil({super.key});

  @override
  State<Perfil> createState() => _PerfilState();
}

class _PerfilState extends State<Perfil> {
  static const int _freeMonthlyLimit = 10;
  static const int _premiumMonthlyLimit = 30;
  int _usedSearchesThisMonth = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<SubscriptionController>().refreshSubscriptionStatus();
    });
  }

  String _currentMonthKey() {
    final now = DateTime.now();
    final month = now.month.toString().padLeft(2, '0');
    return '${now.year}-$month';
  }

  int _monthlyLimit(bool hasActivePlan) {
    return hasActivePlan ? _premiumMonthlyLimit : _freeMonthlyLimit;
  }

  int _remainingSearches(bool hasActivePlan) {
    final limit = _monthlyLimit(hasActivePlan);
    final used = _usedSearchesThisMonth < 0 ? 0 : _usedSearchesThisMonth;
    return (limit - used).clamp(0, limit);
  }

  @override
  Widget build(BuildContext context) {
    final authService = context.watch<AuthService>();
    final subscriptionController = context.watch<SubscriptionController>();
    final usuario = authService.usuario;
    final hasActivePlan = subscriptionController.hasActivePlan;
    final monthlyLimit = _monthlyLimit(hasActivePlan);
    final remainingSearches = _remainingSearches(hasActivePlan);

    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 39, 42, 78),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Container(
              width: double.infinity,
              constraints: const BoxConstraints(maxWidth: 440),
              padding: const EdgeInsets.all(18.0),
              decoration: BoxDecoration(
                color: const Color(0xFFFFFFFF),
                borderRadius: BorderRadius.circular(25.0),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      BackButton(
                        onPressed: () {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const WidgetTree(),
                            ),
                          );
                        },
                      ),
                      const Text(
                        'Perfil e Configurações',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF20284A),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12.0),
                  Container(
                    padding: const EdgeInsets.all(14.0),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF4F6FC),
                      borderRadius: BorderRadius.circular(14.0),
                      border: Border.all(color: const Color(0xFFE0E5F5)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const CircleAvatar(
                              backgroundColor: Color(0xFF4969DA),
                              foregroundColor: Colors.white,
                              child: Icon(Icons.person),
                            ),
                            const SizedBox(width: 12.0),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    usuario?.email ??
                                        'Visitante não autenticado',
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF20284A),
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 2.0),
                                  Text(
                                    hasActivePlan
                                        ? 'Plano ativo ($monthlyLimit buscas/mês)'
                                        : 'Plano gratuito ($monthlyLimit buscas/mês)',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: hasActivePlan
                                          ? const Color(0xFF2E8B67)
                                          : const Color(0xFF5A6282),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14.0),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12.0),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(10.0),
                            border: Border.all(color: const Color(0xFFE3E7F2)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text(
                                    'Saldo mensal de pesquisas',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF20284A),
                                    ),
                                  ),
                                  Text(
                                    _currentMonthKey(),
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Color(0xFF7A819E),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6.0),
                              Text(
                                '$remainingSearches de $monthlyLimit restantes',
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF4969DA),
                                ),
                              ),
                              const SizedBox(height: 8.0),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(6.0),
                                child: LinearProgressIndicator(
                                  minHeight: 8.0,
                                  value: monthlyLimit == 0
                                      ? 0
                                      : (remainingSearches / monthlyLimit)
                                            .clamp(0.0, 1.0),
                                  backgroundColor: const Color(0xFFE7EBF5),
                                  color: const Color(0xFF4969DA),
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (!hasActivePlan) ...[
                          const SizedBox(height: 10.0),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: () {
                                SubscriptionPage.mostrar(context);
                              },
                              icon: const Icon(Icons.workspace_premium),
                              label: const Text('Aumentar limite para 30/mês'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF4969DA),
                                foregroundColor: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 16.0),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(
                      Icons.notifications_outlined,
                      color: Colors.black,
                    ),
                    title: const Text('Notificações'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const Notificacoes(),
                        ),
                      );
                    },
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.history, color: Colors.black),
                    title: const Text('Histórico de Pesquisas'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const HistoricoDePesquisas(),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 12.0),
                  OutlinedButton.icon(
                    onPressed: () async {
                      await context.read<AuthService>().logout();
                    },
                    icon: const Icon(Icons.logout),
                    label: const Padding(
                      padding: EdgeInsets.symmetric(vertical: 14.0),
                      child: Text('Logout', style: TextStyle(fontSize: 16)),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red,
                      side: const BorderSide(color: Colors.redAccent),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
