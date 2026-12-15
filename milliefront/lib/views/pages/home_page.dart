import 'dart:math';

import 'package:flutter/material.dart';
import 'package:milliefront/Modules/subscription_controller.dart';
import 'package:provider/provider.dart';

class AdBannerSlot extends StatefulWidget {
  const AdBannerSlot({super.key, this.hasActivePlan, this.child});

  final bool? hasActivePlan;
  final Widget? child;

  @override
  State<AdBannerSlot> createState() => _AdBannerSlotState();
}

class _AdBannerSlotState extends State<AdBannerSlot> {
  static const _googleCloudAds = [
    {
      'titulo': 'Google Cloud · US\$ 300 em créditos grátis',
      'descricao': 'Implante APIs, bancos de dados e containers no Cloud Run com escala automática.',
      'cta': 'Testar',
      'icone': Icons.cloud_queue,
      'corDestaque': Color(0xFF1A73E8),
    },
    {
      'titulo': 'Google Cloud · Vertex AI & Gemini',
      'descricao': 'Crie e escale aplicações de IA generativa com modelos Gemini em produção.',
      'cta': 'Explorar',
      'icone': Icons.auto_awesome,
      'corDestaque': Color(0xFF0B57D0),
    },
    {
      'titulo': 'Google Cloud · Firebase & Cloud Firestore',
      'descricao': 'Sincronize dados em tempo real e autentique usuários com baixa latência.',
      'cta': 'Saiba mais',
      'icone': Icons.storage_rounded,
      'corDestaque': Color(0xFF1967D2),
    },
    {
      'titulo': 'Google Cloud · BigQuery Serverless',
      'descricao': 'Analise terabytes de dados em segundos com SQL sem gerenciar infraestrutura.',
      'cta': 'Começar',
      'icone': Icons.analytics_outlined,
      'corDestaque': Color(0xFF185ABC),
    },
  ];

  late Map<String, dynamic> _anuncioAtual;

  @override
  void initState() {
    super.initState();
    _sortearAnuncio();
  }

  void _sortearAnuncio() {
    final random = Random();
    _anuncioAtual = _googleCloudAds[random.nextInt(_googleCloudAds.length)];
  }

  @override
  Widget build(BuildContext context) {
    final isSubscriber =
        widget.hasActivePlan ??
        context.watch<SubscriptionController>().hasActivePlan;

    if (isSubscriber) {
      return const SizedBox.shrink();
    }

    if (widget.child != null) {
      return widget.child!;
    }

    final corDestaque = _anuncioAtual['corDestaque'] as Color;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20.0),
      padding: const EdgeInsets.all(12.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10.0),
        border: Border.all(color: const Color(0xFFDADCE0)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 6.0,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 6.0,
                  vertical: 2.0,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F0FE),
                  borderRadius: BorderRadius.circular(4.0),
                ),
                child: Text(
                  'Anúncio · Google Cloud',
                  style: TextStyle(
                    fontSize: 10.0,
                    fontWeight: FontWeight.w700,
                    color: corDestaque,
                  ),
                ),
              ),
              const Spacer(),
              InkWell(
                onTap: () => setState(_sortearAnuncio),
                borderRadius: BorderRadius.circular(12.0),
                child: const Padding(
                  padding: EdgeInsets.all(2.0),
                  child: Icon(
                    Icons.refresh,
                    size: 16.0,
                    color: Color(0xFF5F6368),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8.0),
          Row(
            children: [
              Container(
                width: 38.0,
                height: 38.0,
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F0FE),
                  borderRadius: BorderRadius.circular(8.0),
                ),
                child: Icon(
                  _anuncioAtual['icone'] as IconData,
                  color: corDestaque,
                  size: 22.0,
                ),
              ),
              const SizedBox(width: 10.0),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _anuncioAtual['titulo'] as String,
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF202124),
                      ),
                    ),
                    const SizedBox(height: 2.0),
                    Text(
                      _anuncioAtual['descricao'] as String,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: Color(0xFF5F6368),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8.0),
              FilledButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Simulação de clique: ${_anuncioAtual['titulo']}',
                      ),
                      duration: const Duration(seconds: 2),
                    ),
                  );
                },
                style: FilledButton.styleFrom(
                  backgroundColor: corDestaque,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10.0,
                    vertical: 6.0,
                  ),
                  minimumSize: const Size(0, 32),
                  textStyle: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                child: Text(_anuncioAtual['cta'] as String),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key, this.hasActivePlan});

  final bool? hasActivePlan;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  static const _promocoes = [
    {
      'titulo': 'Promoção 1',
      'descricao': 'Descrição da promoção 1.',
      'imagem': 'assets/images/promo1.jpg',
    },
    {
      'titulo': 'Promoção 2',
      'descricao': 'Descrição da promoção 2.',
      'imagem': 'assets/images/promo2.jpg',
    },
    {
      'titulo': 'Promoção 3',
      'descricao': 'Descrição da promoção 3.',
      'imagem': 'assets/images/promo3.jpg',
    },
    {
      'titulo': 'Promoção 4',
      'descricao': 'Descrição da promoção 4.',
      'imagem': 'assets/images/promo4.jpg',
    },
    {
      'titulo': 'Promoção 5',
      'descricao': 'Descrição da promoção 5.',
      'imagem': 'assets/images/promo5.jpg',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      color: const Color.fromARGB(255, 25, 25, 80),
      child: Container(
        color: const Color(0x80353a4c),
        child: Stack(
          children: [
            SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 16.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Container(
                    decoration: const BoxDecoration(
                      borderRadius: BorderRadius.vertical(
                        top: Radius.zero,
                        bottom: Radius.circular(10.0),
                      ),
                      gradient: LinearGradient(
                        colors: [Color(0xff367adf), Color(0xff394988)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    height: 200.0,
                    width: double.infinity,
                    child: Center(
                      child: Image.asset(
                        'assets/images/Ilustracao414_3.png',
                        height: 165,
                        width: 300,
                        fit: BoxFit.contain,
                        errorBuilder: (_, __, ___) => const Icon(
                          Icons.flight_takeoff,
                          size: 64,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20.0),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0),
                    child: SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.of(context).pushNamed('/subscription');
                        },
                        icon: const Icon(Icons.workspace_premium),
                        label: const Text('Planos de Assinatura'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xff367adf),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12.0),
                  AdBannerSlot(hasActivePlan: widget.hasActivePlan),
                  const SizedBox(height: 16.0),
                  SizedBox(
                    width: double.infinity,
                    height: 300.0,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      itemCount: _promocoes.length,
                      itemBuilder: (context, index) {
                        final promo = _promocoes[index];
                        return Card(
                          elevation: 3.0,
                          margin: const EdgeInsets.only(right: 12.0),
                          clipBehavior: Clip.antiAlias,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12.0),
                          ),
                          child: Container(
                            width: 200.0,
                            decoration: const BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Color.fromARGB(255, 165, 165, 250),
                                  Color.fromARGB(255, 30, 30, 250),
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                            ),
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                Image.asset(
                                  promo['imagem']!,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) =>
                                      const SizedBox.shrink(),
                                ),
                                Container(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        Colors.black.withValues(alpha: 0.55),
                                        Colors.black.withValues(alpha: 0.15),
                                      ],
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.all(10.0),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        promo['titulo']!,
                                        style: const TextStyle(
                                          fontSize: 18.0,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                        ),
                                      ),
                                      const SizedBox(height: 8.0),
                                      Text(
                                        promo['descricao']!,
                                        style: const TextStyle(
                                          fontSize: 14.0,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                InkWell(
                  onTap: () {
                    Navigator.of(context).pushNamed('/Perfil');
                  },
                  child: const Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 12.0,
                      vertical: 6.0,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.person_outline, color: Colors.white),
                        SizedBox(height: 4.0),
                        Text(
                          'Perfil',
                          style: TextStyle(fontSize: 12.0, color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
