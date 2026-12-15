import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:milliefront/services/auth_service.dart';
import 'package:provider/provider.dart';

class HistoricoDePesquisas extends StatelessWidget {
  const HistoricoDePesquisas({super.key, this.onSelecionarPesquisa});

  final ValueChanged<Map<String, dynamic>?>? onSelecionarPesquisa;

  String _formatarData(dynamic timestamp) {
    if (timestamp is Timestamp) {
      final dt = timestamp.toDate().toLocal();
      final dia = dt.day.toString().padLeft(2, '0');
      final mes = dt.month.toString().padLeft(2, '0');
      final ano = dt.year.toString();
      final hora = dt.hour.toString().padLeft(2, '0');
      final min = dt.minute.toString().padLeft(2, '0');
      return '$dia/$mes/$ano às $hora:$min';
    }
    return 'Data não informada';
  }

  String _formatarRota(Map<String, dynamic> data) {
    final origem = (data['origem'] ?? '').toString().trim().toUpperCase();
    final destino = (data['destino'] ?? '').toString().trim().toUpperCase();
    if (origem.isNotEmpty && destino.isNotEmpty) {
      return '$origem → $destino';
    }
    final termo = (data['termo'] ?? data['query'] ?? '').toString().trim();
    return termo.isNotEmpty ? termo : 'Pesquisa registrada';
  }

  String _formatarSubtitulo(Map<String, dynamic> data) {
    final partes = <String>[];

    final dataVoo = (data['dataIda'] ?? data['data'] ?? '').toString().trim();
    if (dataVoo.isNotEmpty) {
      partes.add('Ida: $dataVoo');
    }

    final adultos = data['adultos'];
    if (adultos != null) {
      partes.add('$adultos adulto(s)');
    }

    final resumoValor = (data['resumoValor'] ?? '').toString().trim();
    if (resumoValor.isNotEmpty) {
      partes.add(resumoValor);
    }

    partes.add(_formatarData(data['createdAt']));
    return partes.join(' • ');
  }

  @override
  Widget build(BuildContext context) {
    final uid = context.watch<AuthService>().usuario?.uid;

    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 39, 42, 78),
      appBar: AppBar(
        backgroundColor: const Color(0xFF20284A),
        foregroundColor: Colors.white,
        title: const Text('Histórico de Pesquisas'),
      ),
      body: uid == null
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(24.0),
                child: Text(
                  'Faça login para visualizar seu histórico de pesquisas.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white, fontSize: 15),
                ),
              ),
            )
          : StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('users')
                  .doc(uid)
                  .collection('search_history')
                  .orderBy('createdAt', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(color: Color(0xFF4969DA)),
                  );
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Text(
                        'Erro ao carregar histórico:\n${snapshot.error}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                  );
                }

                final docs = snapshot.data?.docs ?? [];
                if (docs.isEmpty) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24.0),
                      child: Text(
                        'Nenhuma pesquisa registrada até o momento.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.white70, fontSize: 15),
                      ),
                    ),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.all(16.0),
                  itemCount: docs.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10.0),
                  itemBuilder: (context, index) {
                    final doc = docs[index];
                    final rawData = doc.data();
                    final data = rawData is Map<String, dynamic>
                        ? rawData
                        : Map<String, dynamic>.from(rawData as Map);
                    final titulo = _formatarRota(data);
                    final subtitulo = _formatarSubtitulo(data);
                    return Card(
                      color: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14.0),
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14.0,
                          vertical: 8.0,
                        ),
                        leading: const CircleAvatar(
                          backgroundColor: Color(0xFF4969DA),
                          foregroundColor: Colors.white,
                          child: Icon(Icons.travel_explore),
                        ),
                        title: Text(
                          titulo,
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF20284A),
                          ),
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 4.0),
                          child: Text(
                            subtitulo,
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: Color(0xFF5A6282),
                            ),
                          ),
                        ),
                        trailing: IconButton(
                          icon: const Icon(
                            Icons.delete_outline,
                            color: Colors.redAccent,
                          ),
                          tooltip: 'Remover',
                          onPressed: () async {
                            await doc.reference.delete();
                          },
                        ),
                        onTap: onSelecionarPesquisa != null
                            ? () {
                                onSelecionarPesquisa!({'id': doc.id, ...data});
                                Navigator.of(context).pop();
                              }
                            : null,
                      ),
                    );
                  },
                );
              },
            ),
    );
  }
}
