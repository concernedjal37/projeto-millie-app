import 'package:flutter/material.dart';
import 'package:milliefront/Models/Product_model.dart';
import 'package:milliefront/Modules/subscription_controller.dart';
import 'package:milliefront/Modules/subscription_state.dart';
import 'package:provider/provider.dart';

class SubscriptionPage extends StatefulWidget {
  const SubscriptionPage({
    super.key,
    this.produtos,
    this.produtoSelecionado,
    this.onAssinar,
  });

  final List<ProductModel>? produtos;
  final ProductModel? produtoSelecionado;
  final ValueChanged<ProductModel>? onAssinar;

  static Future<void> mostrar(BuildContext context) {
    return showDialog<void>(
      context: context,
      barrierColor: const Color(0xCC252A59),
      builder: (context) => const SubscriptionPage(),
    );
  }

  @override
  State<SubscriptionPage> createState() => _SubscriptionPageState();
}

class _SubscriptionPageState extends State<SubscriptionPage> {
  final SubscriptionController controller = SubscriptionController();
  late List<ProductModel> _produtos;
  ProductModel? _produtoSelecionado;

  @override
  void initState() {
    super.initState();

    _produtos = _deduplicarProdutos(
      widget.produtos ??
          [
            ProductModel(
              id: 'prod_3m',
              name: '3 meses',
              description: null,
              interval: 'month',
              currency: 'brl',
              amount: 29900,
              priceId: 'price_3m',
            ),
            ProductModel(
              id: 'prod_6m',
              name: '6 meses',
              description: null,
              interval: 'month',
              currency: 'brl',
              amount: 54900,
              priceId: 'price_6m',
            ),
            ProductModel(
              id: 'prod_12m',
              name: '12 meses',
              description: null,
              interval: 'month',
              currency: 'brl',
              amount: 95900,
              priceId: 'price_12m',
            ),
          ],
    );

    _atualizarProdutoSelecionado();

    controller.addListener(_onControllerStateChanged);
    controller.loadProducts();
  }

  List<ProductModel> _deduplicarProdutos(List<ProductModel> lista) {
    final mapa = <String, ProductModel>{};
    for (final produto in lista) {
      if (produto.id.trim().isEmpty && produto.name.trim().isEmpty) continue;
      final chave = produto.id.trim().isNotEmpty
          ? produto.id.trim()
          : produto.name.trim().toLowerCase();
      mapa.putIfAbsent(chave, () => produto);
    }
    return mapa.values.toList();
  }

  void _onControllerStateChanged() {
    if (controller.state is SubscriptionLoaded) {
      final products = (controller.state as SubscriptionLoaded).products;
      final unicos = _deduplicarProdutos(products);

      if (mounted && unicos.isNotEmpty) {
        setState(() {
          _produtos = unicos;
          _atualizarProdutoSelecionado();
        });
      }
    }
  }

  void _atualizarProdutoSelecionado() {
    if (_produtos.isEmpty) {
      _produtoSelecionado = null;
      return;
    }

    if (widget.produtoSelecionado != null &&
        _produtos.contains(widget.produtoSelecionado)) {
      _produtoSelecionado = widget.produtoSelecionado;
      return;
    }

    _produtoSelecionado = _produtos.firstWhere((produto) {
      final nome = produto.name.toLowerCase();
      return nome.contains('12') || nome.contains('anual');
    }, orElse: () => _produtos.first);
  }

  int _mesesDoProduto(ProductModel produto) {
    final nome = produto.name.trim().toLowerCase();
    if (nome.contains('anual')) return 12;
    final match = RegExp(r'\d+').firstMatch(nome);
    if (match != null) {
      final parsed = int.tryParse(match.group(0)!) ?? 1;
      return parsed > 0 ? parsed : 1;
    }
    return 1;
  }

  int _descontoDoProduto(ProductModel produto) {
    final meses = _mesesDoProduto(produto);
    if (meses >= 12) return 40;
    if (meses >= 6) return 25;
    return 0;
  }

  bool _isMaisPopular(ProductModel produto) {
    final nome = produto.name.trim().toLowerCase();
    return nome.contains('12') || nome.contains('anual');
  }

  @override
  void dispose() {
    controller.removeListener(_onControllerStateChanged);
    controller.dispose();
    super.dispose();
  }

  String _preco(double valor) {
    final texto = valor.toStringAsFixed(
      valor.truncateToDouble() == valor ? 0 : 1,
    );
    return texto.replaceFirst('.', ',');
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
      backgroundColor: Colors.transparent,
      child: ListenableBuilder(
        listenable: controller,
        builder: (context, _) {
          final state = controller.state;

          if (state is SubscriptionInitial) {
            return const SizedBox.shrink();
          }
          if (state is SubscriptionLoading) {
            return const Card(
              color: Colors.white,
              child: Padding(
                padding: EdgeInsets.all(32.0),
                child: SizedBox(
                  height: 60,
                  child: Center(
                    child: CircularProgressIndicator(color: Color(0xFF4969DA)),
                  ),
                ),
              ),
            );
          }
          if (state is SubscriptionFailure) {
            return Card(
              color: Colors.white,
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      color: Colors.red,
                      size: 48,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Erro ao carregar planos:\n${state.message}',
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            );
          }

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 390),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x1F000000),
                      blurRadius: 16,
                      offset: Offset(0, 8),
                    ),
                  ],
                ),
                padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Stack(
                      alignment: Alignment.topCenter,
                      children: [
                        const Padding(
                          padding: EdgeInsets.only(top: 1),
                          child: Text(
                            'Planos Especiais',
                            style: TextStyle(
                              color: Color(0xFF20284A),
                              fontSize: 19,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        Positioned(
                          right: 0,
                          top: -8,
                          child: IconButton(
                            onPressed: () {
                              Navigator.of(context).pop();
                            },
                            icon: const Icon(
                              Icons.close,
                              size: 22,
                              color: Color(0xFF4A5070),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      'Escolha o plano ideal para você',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Color(0xFF9A9FAF), fontSize: 12),
                    ),
                    const SizedBox(height: 14),
                    for (int i = 0; i < _produtos.length; i++) ...[
                      _PlanoCard(
                        key: ValueKey(_produtos[i].id),
                        produto: _produtos[i],
                        precoTotal: _produtos[i].amount / 100.0,
                        precoMensal:
                            (_produtos[i].amount / 100.0) /
                            _mesesDoProduto(_produtos[i]),
                        desconto: _descontoDoProduto(_produtos[i]),
                        maisPopular: _isMaisPopular(_produtos[i]),
                        selecionado: _produtoSelecionado == _produtos[i],
                        precoFormatado: _preco,
                        onTap: () =>
                            setState(() => _produtoSelecionado = _produtos[i]),
                      ),
                      if (i < _produtos.length - 1) const SizedBox(height: 10),
                    ],
                    const SizedBox(height: 14),
                    SizedBox(
                      height: 54,
                      child: ElevatedButton(
                        onPressed: _produtoSelecionado != null
                            ? () async {
                                final selecionado = _produtoSelecionado!;
                                debugPrint(
                                  '[Assinar] Botão pressionado | id=${selecionado.id} | '
                                  'nome=${selecionado.name} | interval=${selecionado.interval} | '
                                  'priceId=${selecionado.priceId} | amount=${selecionado.amount}',
                                );

                                widget.onAssinar?.call(selecionado);

                                try {
                                  debugPrint(
                                    '[Assinar] Chamando controller.subscribe...',
                                  );
                                  await controller.subscribe(selecionado);
                                  debugPrint(
                                    '[Assinar] controller.subscribe concluído com sucesso.',
                                  );
                                  if (context.mounted) {
                                    await context
                                        .read<SubscriptionController>()
                                        .refreshSubscriptionStatus();
                                  }
                                } catch (e, stackTrace) {
                                  debugPrint(
                                    '[Assinar][ERRO] Falha no fluxo: $e',
                                  );
                                  debugPrint('[Assinar][STACK] $stackTrace');
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          'Erro ao abrir pagamento: $e',
                                        ),
                                      ),
                                    );
                                  }
                                }
                              }
                            : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF4969DA),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          textStyle: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        child: const Text('Assinar Agora'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _PlanoCard extends StatelessWidget {
  const _PlanoCard({
    super.key,
    required this.produto,
    required this.precoTotal,
    required this.precoMensal,
    required this.desconto,
    required this.maisPopular,
    required this.selecionado,
    required this.precoFormatado,
    required this.onTap,
  });

  final ProductModel produto;
  final double precoTotal;
  final double precoMensal;
  final int desconto;
  final bool maisPopular;
  final bool selecionado;
  final String Function(double) precoFormatado;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final partesNome = produto.name.trim().split(RegExp(r'\s+'));
    final tituloPrincipal = partesNome.isNotEmpty ? partesNome.first : '';
    final complementoNome = partesNome.length > 1
        ? ' ${partesNome.skip(1).join(' ')}'
        : '';

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Material(
          color: selecionado ? const Color(0xFFF8FAFF) : Colors.white,
          borderRadius: BorderRadius.circular(10),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(10),
            child: Container(
              height: 82,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: selecionado
                      ? const Color(0xFF4969DA)
                      : const Color(0xFFE3E5EB),
                  width: selecionado ? 2 : 1,
                ),
              ),
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        RichText(
                          text: TextSpan(
                            children: [
                              TextSpan(
                                text: tituloPrincipal,
                                style: const TextStyle(
                                  color: Color(0xFF20284A),
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              TextSpan(
                                text: complementoNome,
                                style: const TextStyle(
                                  color: Color(0xFF20284A),
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          desconto == 0
                              ? 'Sem desconto'
                              : 'Economize $desconto%',
                          style: const TextStyle(
                            color: Color(0xFF39A884),
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      RichText(
                        text: TextSpan(
                          children: [
                            const TextSpan(
                              text: 'R\$ ',
                              style: TextStyle(
                                color: Color(0xFF20284A),
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            TextSpan(
                              text: precoFormatado(precoTotal),
                              style: const TextStyle(
                                color: Color(0xFF20284A),
                                fontSize: 21,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'R\$ ${precoFormatado(precoMensal)} / mês',
                        style: const TextStyle(
                          color: Color(0xFFA6A9B4),
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        if (maisPopular)
          Positioned(
            top: -9,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF4969DA),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'Mais Popular',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
