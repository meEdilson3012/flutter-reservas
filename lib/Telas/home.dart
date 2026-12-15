import 'package:barber/Componentes/busca.dart';
import 'package:barber/Componentes/categoria.dart';
import 'package:barber/Componentes/inicial.dart';
import 'package:barber/Componentes/inicioInfo.dart';
import 'package:barber/Componentes/reservaCard.dart';
import 'package:barber/Componentes/servicos.dart';
import 'package:barber/Dados/api.dart';
import 'package:barber/Dados/config.dart';
import 'package:barber/Dados/estado.dart';
import 'package:barber/Dados/modelos.dart';
import 'package:barber/Telas/detalhes.dart';
import 'package:flutter/material.dart';

class _Faixa {
  final double min;
  final double max;
  const _Faixa(this.min, this.max);
  String get rotulo => '${min.round()}–${max.round()} ${Config.moeda}';
}

class Home extends StatefulWidget {
  final ValueChanged<int> onIrPara;
  final bool ativo;
  const Home({super.key, required this.onIrPara, this.ativo = true});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  final _busca = TextEditingController();
  List<Servico>? _porFaixa; // null = todos
  String _categoria = 'Todos';

  @override
  void didUpdateWidget(covariant Home old) {
    super.didUpdateWidget(old);
    if (widget.ativo && !old.ativo) repositorio.atualizar();
  }

  @override
  void dispose() {
    _busca.dispose();
    super.dispose();
  }

  /// Três faixas de preço calculadas a partir dos serviços reais.
  List<_Faixa> _faixas() {
    final p = catalogo.todos.map((s) => s.preco).toList()..sort();
    if (p.length < 3 || p.first == p.last) return [];
    final passo = (p.last - p.first) / 3;
    return [
      _Faixa(p.first, p.first + passo),
      _Faixa(p.first + passo, p.first + 2 * passo),
      _Faixa(p.first + 2 * passo, p.last),
    ];
  }

  Future<void> _escolherCategoria(String rotulo, List<_Faixa> faixas) async {
    _categoria = rotulo;
    if (rotulo == 'Todos') {
      setState(() => _porFaixa = null);
      return;
    }
    final f = faixas.firstWhere((x) => x.rotulo == rotulo);
    try {
      final r = await api.servicosPorPreco(f.min, f.max); // GET .../procurar-servico-pelo-range
      if (mounted && _categoria == rotulo) setState(() => _porFaixa = r);
    } on ApiException catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.mensagem)));
    }
  }

  Future<void> _abrir(Servico s) async {
    final reservou = await Navigator.push<bool>(
      context,
      MaterialPageRoute<bool>(builder: (_) => Detalhes(servico: s)),
    );
    if (reservou == true) widget.onIrPara(2);
  }

  Future<void> _recarregar() async {
    await Future.wait([catalogo.carregar(), repositorio.atualizar()]);
    if (mounted) setState(() => _porFaixa = null);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([catalogo, repositorio, _busca]),
      builder: (context, _) {
        final faixas = _faixas();
        final chips = ['Todos', ...faixas.map((f) => f.rotulo)];
        final base = _porFaixa ?? catalogo.todos;
        final termo = _busca.text.trim().toLowerCase();
        final servicos = base.where((s) => termo.isEmpty || s.nome.toLowerCase().contains(termo)).toList();
        final principal = repositorio.principal;

        return RefreshIndicator(
          color: Cores.verde,
          backgroundColor: Cores.superficie,
          onRefresh: _recarregar,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(10, 10, 10, 120),
            children: [
              Container(
                height: 220,
                padding: const EdgeInsets.all(14),
                alignment: Alignment.bottomCenter,
                decoration: BoxDecoration(
                  color: Cores.superficie,
                  borderRadius: BorderRadius.circular(24),
                  image: DecorationImage(
                    image: const NetworkImage(Config.imagemCapa),
                    fit: BoxFit.cover,
                    onError: (_, __) {},
                  ),
                ),
                child: const LocationWidget(title: Config.nomeBarbearia, subtitle: Config.endereco),
              ),
              if (principal != null) ...[
                const SizedBox(height: 20),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 6),
                  child: Text('A sua reserva',
                      style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700)),
                ),
                const SizedBox(height: 10),
                ReservaCard(
                  reserva: principal,
                  posicao: repositorio.posicao[principal.id],
                  cadeira: repositorio.cadeira[principal.id],
                  onTap: () => widget.onIrPara(2),
                ),
              ],
              const SizedBox(height: 20),
              
              if (faixas.isNotEmpty) ...[
                const SizedBox(height: 16),
                ServiceCategoryFilter(
                  key: ValueKey(chips.join('|')),
                  categories: chips,
                  onSelected: (c) => _escolherCategoria(c, faixas),
                ),
              ],
              const SizedBox(height: 20),
              if (catalogo.carregando && catalogo.todos.isEmpty)
                const EstadoCarregando()
              else if (catalogo.erro != null && catalogo.todos.isEmpty)
                EstadoMensagem(
                  icone: Icons.cloud_off,
                  titulo: 'Não foi possível carregar os serviços',
                  texto: catalogo.erro,
                  acao: 'Tentar de novo',
                  onAcao: catalogo.carregar,
                )
              else
                DarkHairdressingSection(
                  title: 'Serviços',
                  items: [
                    for (final s in servicos.take(8))
                      ServiceItem(
                        horizontal: true,
                        name: s.nome,
                        price: s.preco,
                        priceLabel: s.precoTexto,
                        subtitle: s.duracaoTexto,
                        payload: s,
                      ),
                  ],
                  onSeeAll: () => widget.onIrPara(1),
                  onItemTap: (i) => _abrir(i.payload as Servico),
                  onAddTap: (i) => _abrir(i.payload as Servico),
                ),
            ],
          ),
        );
      },
    );
  }
}
