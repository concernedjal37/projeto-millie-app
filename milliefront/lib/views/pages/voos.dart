import 'dart:async';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:milliefront/Modules/subscription_controller.dart';
import 'package:milliefront/Modules/subscription_page.dart';
import 'package:milliefront/views/pages/home_page.dart';
import 'package:provider/provider.dart';

import '../../services/java_worker_service.dart';

class Voos extends StatefulWidget {
  const Voos({super.key});
  @override
  // ignore: library_private_types_in_public_api
  _VoosState createState() => _VoosState();
}

class _VoosState extends State<Voos> {
  static const int _freeMonthlyLimit = 10;
  static const int _premiumMonthlyLimit = 30;

  final TextEditingController _origemController = TextEditingController();
  final TextEditingController _destinoController = TextEditingController();
  final TextEditingController _dataIdaController = TextEditingController();
  final TextEditingController _dataVoltaController = TextEditingController();
  final TextEditingController _adultosController = TextEditingController(
    text: '1',
  );
  final TextEditingController _criancasController = TextEditingController(
    text: '0',
  );
  final TextEditingController _bebesController = TextEditingController(
    text: '0',
  );

  bool _enviando = false;
  bool _pesquisaRealizada = false;
  List<dynamic> _passagens = [];

  @override
  void dispose() {
    _origemController.dispose();
    _destinoController.dispose();
    _dataIdaController.dispose();
    _dataVoltaController.dispose();
    _adultosController.dispose();
    _criancasController.dispose();
    _bebesController.dispose();
    super.dispose();
  }

  Future<void> _selecionarData(TextEditingController controller) async {
    final DateTime? selecionada = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (selecionada != null) {
      final dia = selecionada.day.toString().padLeft(2, '0');
      final mes = selecionada.month.toString().padLeft(2, '0');
      final ano = selecionada.year.toString();
      setState(() {
        controller.text = '$ano-$mes-$dia';
      });
    }
  }

  String _formatarValor(dynamic valor) {
    if (valor == null) return '-';
    final numero = valor is num
        ? valor.toDouble()
        : double.tryParse(valor.toString());
    if (numero == null) return valor.toString();
    return 'R\$ ${numero.toStringAsFixed(2).replaceAll('.', ',')}';
  }

  String _chaveMesAtual() {
    final agora = DateTime.now();
    final mes = agora.month.toString().padLeft(2, '0');
    return '${agora.year}-$mes';
  }

  Future<int> _saldoRestanteNoMes(bool hasActivePlan) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    final limite = hasActivePlan ? _premiumMonthlyLimit : _freeMonthlyLimit;
    if (uid == null) return limite;

    final snapshot = await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('search_history')
        .where('mesReferencia', isEqualTo: _chaveMesAtual())
        .get();

    final usadas = snapshot.docs.length;
    return (limite - usadas).clamp(0, limite);
  }

  String _montarResumoValor(List<dynamic> passagens) {
    if (passagens.isEmpty) return 'Sem resultados';

    double? menorValor;
    for (final item in passagens) {
      if (item is Map) {
        final raw = item['valor_original'] ?? item['valor_cotacao'];
        final numero = raw is num
            ? raw.toDouble()
            : double.tryParse(raw?.toString() ?? '');
        if (numero != null && (menorValor == null || numero < menorValor)) {
          menorValor = numero;
        }
      }
    }

    if (menorValor == null) {
      return '${passagens.length} opção(ões)';
    }
    return 'A partir de ${_formatarValor(menorValor)}';
  }

  Future<void> _salvarHistoricoPesquisa({
    required String origem,
    required String destino,
    required String dataIda,
    required int adultos,
    required String resumoValor,
  }) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('search_history')
        .add({
          'origem': origem,
          'destino': destino,
          'dataIda': dataIda,
          'adultos': adultos,
          'resumoValor': resumoValor,
          'mesReferencia': _chaveMesAtual(),
          'createdAt': FieldValue.serverTimestamp(),
        });
  }

  Future<void> _aoClicarPesquisar() async {
    final origem = _origemController.text.trim().toUpperCase();
    final destino = _destinoController.text.trim().toUpperCase();
    final dataIda = _dataIdaController.text.trim();
    final dataVolta = _dataVoltaController.text.trim();
    final adultos = int.tryParse(_adultosController.text.trim()) ?? 1;
    final criancas = int.tryParse(_criancasController.text.trim()) ?? 0;
    final bebes = int.tryParse(_bebesController.text.trim()) ?? 0;

    if (origem.isEmpty || destino.isEmpty || dataIda.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Preencha origem, destino e data de ida.'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    final hasActivePlan = context.read<SubscriptionController>().hasActivePlan;
    final saldoRestante = await _saldoRestanteNoMes(hasActivePlan);

    if (!mounted) return;

    if (saldoRestante == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Seu saldo mensal de pesquisas acabou.'),
          backgroundColor: Colors.red.shade700,
          action: hasActivePlan
              ? null
              : SnackBarAction(
                  label: 'Assinar',
                  textColor: Colors.white,
                  onPressed: () {
                    SubscriptionPage.mostrar(context);
                  },
                ),
        ),
      );
      return;
    }

    setState(() {
      _enviando = true;
      _pesquisaRealizada = true;
    });

    try {
      final resultado = await JavaWorkerService.iniciarExtracao(
        origem: origem,
        destino: destino,
        dataIda: dataIda,
        dataVolta: dataVolta,
        adultos: adultos,
        criancas: criancas,
        bebes: bebes,
      );

      if (!mounted) return;

      final resumoValor = _montarResumoValor(resultado);

      setState(() {
        _passagens = resultado;
      });

      unawaited(
        _salvarHistoricoPesquisa(
          origem: origem,
          destino: destino,
          dataIda: dataIda,
          adultos: adultos,
          resumoValor: resumoValor,
        ),
      );

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${_passagens.length} passagem(ns) recebida(s) do Java.',
          ),
          backgroundColor: Colors.green.shade700,
        ),
      );
    } on PlatformException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Falha: ${e.message}'),
          backgroundColor: Colors.red.shade700,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _enviando = false);
      }
    }
  }

  InputDecoration _estiloCampo(String hint, {Widget? suffixIcon}) {
    return InputDecoration(
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8.0)),
      isDense: true,
      filled: true,
      fillColor: Colors.grey[100],
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      hintText: hint,
      hintStyle: const TextStyle(color: Color(0xd0000000), fontSize: 14.0),
      suffixIcon: suffixIcon,
      suffixIconConstraints: const BoxConstraints(minWidth: 36, minHeight: 36),
    );
  }

  var fileDic = File('projeto-millie-app/milliefront/lib/views/dic_aero.txt');

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        color: const Color.fromARGB(255, 25, 25, 80),
        width: double.infinity,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12.0),
                    gradient: const LinearGradient(
                      colors: [Color(0xff367adf), Color(0xff394988)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.fromLTRB(
                          12.0,
                          14.0,
                          12.0,
                          10.0,
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            TextField(
                              controller: _origemController,
                              style: const TextStyle(color: Color(0xd0000000)),
                              decoration: _estiloCampo('Local de origem:'),
                            ),
                            const SizedBox(height: 10),
                            TextField(
                              controller: _destinoController,
                              style: const TextStyle(color: Color(0xd0000000)),
                              decoration: _estiloCampo('Local de destino:'),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    controller: _dataIdaController,
                                    readOnly: true,
                                    onTap: () =>
                                        _selecionarData(_dataIdaController),
                                    style: const TextStyle(
                                      color: Color(0xd0000000),
                                    ),
                                    decoration: _estiloCampo(
                                      'Data de ida:',
                                      suffixIcon: const Icon(
                                        Icons.calendar_today,
                                        color: Color(0xd0000000),
                                        size: 18,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: TextField(
                                    controller: _dataVoltaController,
                                    readOnly: true,
                                    onTap: () =>
                                        _selecionarData(_dataVoltaController),
                                    style: const TextStyle(
                                      color: Color(0xd0000000),
                                    ),
                                    decoration: _estiloCampo(
                                      'Volta:',
                                      suffixIcon:
                                          _dataVoltaController.text.isNotEmpty
                                          ? IconButton(
                                              icon: const Icon(
                                                Icons.clear,
                                                color: Color(0xd0000000),
                                                size: 18,
                                              ),
                                              onPressed: () {
                                                setState(() {
                                                  _dataVoltaController.clear();
                                                });
                                              },
                                            )
                                          : const Icon(
                                              Icons.calendar_today,
                                              color: Color(0xd0000000),
                                              size: 18,
                                            ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    controller: _adultosController,
                                    keyboardType: TextInputType.number,
                                    inputFormatters: [
                                      FilteringTextInputFormatter.digitsOnly,
                                    ],
                                    style: const TextStyle(
                                      color: Color(0xd0000000),
                                    ),
                                    decoration: _estiloCampo('Adultos')
                                        .copyWith(
                                          labelText: 'Adultos',
                                          floatingLabelBehavior:
                                              FloatingLabelBehavior.always,
                                          labelStyle: const TextStyle(
                                            color: Colors.black,
                                            fontWeight: FontWeight.w600,
                                            fontSize: 14,
                                          ),
                                        ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: TextField(
                                    controller: _criancasController,
                                    keyboardType: TextInputType.number,
                                    inputFormatters: [
                                      FilteringTextInputFormatter.digitsOnly,
                                    ],
                                    style: const TextStyle(
                                      color: Color(0xd0000000),
                                    ),
                                    decoration: _estiloCampo('Crianças')
                                        .copyWith(
                                          labelText: 'Crianças',
                                          floatingLabelBehavior:
                                              FloatingLabelBehavior.always,
                                          labelStyle: const TextStyle(
                                            color: Colors.black,
                                            fontWeight: FontWeight.w600,
                                            fontSize: 14,
                                          ),
                                        ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: TextField(
                                    controller: _bebesController,
                                    keyboardType: TextInputType.number,
                                    inputFormatters: [
                                      FilteringTextInputFormatter.digitsOnly,
                                    ],
                                    style: const TextStyle(
                                      color: Color(0xd0000000),
                                    ),
                                    decoration: _estiloCampo('Bebês').copyWith(
                                      labelText: 'Bebês',
                                      floatingLabelBehavior:
                                          FloatingLabelBehavior.always,
                                      labelStyle: const TextStyle(
                                        color: Colors.black,
                                        fontWeight: FontWeight.w600,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            Padding(
                              padding: const EdgeInsets.only(
                                top: 14.0,
                                bottom: 4.0,
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceEvenly,
                                children: [
                                  ElevatedButton(
                                    onPressed: () {},
                                    child: const Text("Filtro"),
                                  ),
                                  ElevatedButton.icon(
                                    onPressed: _enviando
                                        ? null
                                        : _aoClicarPesquisar,
                                    icon: _enviando
                                        ? const SizedBox(
                                            width: 16,
                                            height: 16,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                            ),
                                          )
                                        : const Icon(Icons.search, size: 18),
                                    label: Text(
                                      _enviando ? "Buscando..." : "Pesquisar",
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Padding(
                        padding: EdgeInsets.only(bottom: 12.0),
                        child: AdBannerSlot(),
                      ),
                      Flexible(
                        child: Container(
                          decoration: const BoxDecoration(
                            borderRadius: BorderRadius.vertical(
                              top: Radius.zero,
                              bottom: Radius.circular(12.0),
                            ),
                            color: Color(0x80353a4c),
                          ),
                          width: double.infinity,
                          child: _enviando
                              ? const Center(child: CircularProgressIndicator())
                              : _passagens.isEmpty
                              ? Center(
                                  child: Text(
                                    _pesquisaRealizada
                                        ? 'Nenhuma passagem encontrada.'
                                        : 'Preencha os dados e toque em Pesquisar.',
                                    style: const TextStyle(
                                      color: Colors.white70,
                                    ),
                                  ),
                                )
                              : ListView.builder(
                                  padding: const EdgeInsets.all(8.0),
                                  itemCount: _passagens.length,
                                  itemBuilder: (context, index) {
                                    final item = _passagens[index];
                                    final agencia =
                                        item['agencia']?.toString() ??
                                        'Agência';
                                    final origemItem =
                                        item['origem']?.toString() ?? '';
                                    final destinoItem =
                                        item['destino']?.toString() ?? '';
                                    final duracao =
                                        item['duracao']?.toString() ?? '';

                                    final valorOriginal = _formatarValor(
                                      item['valor_original'],
                                    );
                                    final valorTransfBoni = _formatarValor(
                                      item['valor_transf_boni'],
                                    );
                                    final valorCompraBoni = _formatarValor(
                                      item['valor_compra_boni'],
                                    );
                                    final valorCotacao = _formatarValor(
                                      item['valor_cotacao'],
                                    );

                                    return Card(
                                      elevation: 5,
                                      child: ListTile(
                                        title: Text(
                                          '$agencia • $origemItem → $destinoItem',
                                        ),
                                        subtitle: Padding(
                                          padding: const EdgeInsets.only(
                                            top: 6.0,
                                          ),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              if (duracao.isNotEmpty)
                                                Text('Duração: $duracao'),
                                              Text(
                                                'Valor original: $valorOriginal',
                                              ),
                                              Text(
                                                'Transferência bonificada: $valorTransfBoni',
                                              ),
                                              Text(
                                                'Compra bonificada: $valorCompraBoni',
                                              ),
                                              Text('Cotação: $valorCotacao'),
                                            ],
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
