import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../services/java_worker_service.dart';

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
        controller.text = '$dia/$mes/$ano';
      });
    }
  }

  Future<void> _aoClicarPesquisar() async {
    setState(() => _enviando = true);

    try {
      final mensagem = await JavaWorkerService.iniciarExtracao();

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(mensagem),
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
      contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      hintText: hint,
      hintStyle: const TextStyle(color: Color(0xd0ffffff), fontSize: 15.0),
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
                            // Origem e Destino (1 para cada)
                            TextField(
                              controller: _origemController,
                              style: const TextStyle(color: Colors.white),
                              decoration: _estiloCampo('Local de origem:'),
                            ),
                            const SizedBox(height: 8),
                            TextField(
                              controller: _destinoController,
                              style: const TextStyle(color: Colors.white),
                              decoration: _estiloCampo('Local de destino:'),
                            ),
                            const SizedBox(height: 8),

                            // Data de Ida e Data de Volta (opcional)
                            Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    controller: _dataIdaController,
                                    readOnly: true,
                                    onTap: () =>
                                        _selecionarData(_dataIdaController),
                                    style: const TextStyle(color: Colors.white),
                                    decoration: _estiloCampo(
                                      'Data de ida:',
                                      suffixIcon: const Icon(
                                        Icons.calendar_today,
                                        color: Color(0xd0ffffff),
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
                                    style: const TextStyle(color: Colors.white),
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
                                              color: Color(0xd0ffffff),
                                              size: 18,
                                            ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),

                            // Passageiros (Adultos, Crianças, Bebês)
                            Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    controller: _adultosController,
                                    keyboardType: TextInputType.number,
                                    inputFormatters: [
                                      FilteringTextInputFormatter.digitsOnly,
                                    ],
                                    style: const TextStyle(color: Colors.white),
                                    decoration: _estiloCampo('Adultos')
                                        .copyWith(
                                          labelText: 'Adultos',
                                          labelStyle: const TextStyle(
                                            color: Color(0xd0ffffff),
                                            fontSize: 13,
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
                                    style: const TextStyle(color: Colors.white),
                                    decoration: _estiloCampo('Crianças')
                                        .copyWith(
                                          labelText: 'Crianças',
                                          labelStyle: const TextStyle(
                                            color: Color(0xd0ffffff),
                                            fontSize: 13,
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
                                    style: const TextStyle(color: Colors.white),
                                    decoration: _estiloCampo('Bebês').copyWith(
                                      labelText: 'Bebês',
                                      labelStyle: const TextStyle(
                                        color: Color(0xd0ffffff),
                                        fontSize: 13,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            // Botões Filtro e Confirmar/Pesquisar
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
                                      _enviando ? "Enviando..." : "Pesquisar",
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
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
                          child: ListView(
                            padding: const EdgeInsets.all(5.0),
                            scrollDirection: Axis.vertical,
                            children: const [
                              Card(
                                elevation: 5,
                                child: ListTile(
                                  title: Text("Voo 1"),
                                  subtitle: Text("Detalhes do voo 1"),
                                ),
                              ),
                              Card(
                                elevation: 5,
                                child: ListTile(
                                  title: Text("Voo 2"),
                                  subtitle: Text("Detalhes do voo 2"),
                                ),
                              ),
                              Card(
                                elevation: 5,
                                child: ListTile(
                                  title: Text("Voo 3"),
                                  subtitle: Text("Detalhes do voo 3"),
                                ),
                              ),
                            ],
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
