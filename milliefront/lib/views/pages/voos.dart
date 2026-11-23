import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:dictionary_api_free/dictionary_api_free.dart';

import 'dart:io';

import '../../services/java_worker_service.dart';

void main() async {
  String file = '../lib/views/pages/dic_aero.txt';
  var path = Uri.parse('.').resolveUri(Uri.file(file)).toFilePath();
  print(path);
  if (path == '') path = '.';
  var resolved = await File(path).resolveSymbolicLinks();
  print(resolved);

  File(resolved).readAsString().then((String contents) {
    print(contents);
  });
}

class Voos extends StatefulWidget {
  const Voos({super.key});
  @override
  // ignore: library_private_types_in_public_api
  _VoosState createState() => _VoosState();
}

class _VoosState extends State<Voos> {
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

  // [ALTERAÇÃO 1] Lista dinâmica para receber as passagens retornadas pelo Java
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

  // [ALTERAÇÃO 2 e 3] Envia os parâmetros do formulário ao Java e recebe a lista de passagens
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

    setState(() {
      _enviando = true;
      _pesquisaRealizada = true;
    });

    try {
      // Adapte JavaWorkerService.iniciarExtracao para aceitar esses parâmetros e retornar List>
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

      setState(() {
        _passagens = resultado;
      });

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
      border: const OutlineInputBorder(),
      isDense: true,
      filled: true,
      fillColor: Colors.grey[100],
      contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      hintText: hint,
      hintStyle: const TextStyle(color: Color(0xd0000000), fontSize: 15.0),
      suffixIcon: suffixIcon,
    );
  }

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
                padding: const EdgeInsets.all(10.0),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10.0),
                    gradient: const LinearGradient(
                      colors: [
                        Color.fromARGB(255, 165, 165, 250),
                        Color.fromARGB(255, 30, 30, 250),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10.0),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            TextField(
                              controller: _origemController,
                              style: const TextStyle(color: Color(0xd0000000)),
                              decoration: _estiloCampo('Local de origem:'),
                            ),
                            const SizedBox(height: 8),
                            TextField(
                              controller: _destinoController,
                              style: const TextStyle(color: Color(0xd0000000)),
                              decoration: _estiloCampo('Local de destino:'),
                            ),
                            const SizedBox(height: 8),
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
                                const SizedBox(width: 8),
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
                                      'Volta (opcional):',
                                      suffixIcon:
                                          _dataVoltaController.text.isNotEmpty
                                          ? IconButton(
                                              icon: const Icon(
                                                Icons.clear,
                                                color: Color(0xd0ffffff),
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
                            const SizedBox(height: 8),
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
                                          labelStyle: const TextStyle(
                                            color: Color(0xd0000000),
                                            fontSize: 15,
                                          ),
                                        ),
                                  ),
                                ),
                                const SizedBox(width: 8),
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
                                          labelStyle: const TextStyle(
                                            color: Color(0xd0000000),
                                            fontSize: 15,
                                          ),
                                        ),
                                  ),
                                ),
                                const SizedBox(width: 8),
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
                                      labelStyle: const TextStyle(
                                        color: Color(0xd0000000),
                                        fontSize: 15,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            Container(
                              padding: const EdgeInsets.only(top: 8.0),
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
                      // [ALTERAÇÃO 4] Lista dinâmica renderizando os dados vindos do Java
                      Flexible(
                        child: Container(
                          decoration: const BoxDecoration(
                            borderRadius: BorderRadius.vertical(
                              top: Radius.zero,
                              bottom: Radius.circular(10.0),
                            ),
                            color: Color(0xff303070),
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
                                  padding: const EdgeInsets.all(5.0),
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
