import 'package:barber/Componentes/busca.dart';
import 'package:barber/Componentes/inicial.dart';
import 'package:barber/Componentes/servicos.dart';
import 'package:barber/Dados/config.dart';
import 'package:barber/Dados/estado.dart';
import 'package:barber/Dados/modelos.dart';
import 'package:barber/Telas/detalhes.dart';
import 'package:flutter/material.dart';

class Service extends StatefulWidget {
  final ValueChanged<int> onIrPara;
  const Service({super.key, required this.onIrPara});

  @override
  State<Service> createState() => _ServiceState();
}

class _ServiceState extends State<Service> {
  final _busca = TextEditingController();

  @override
  void dispose() {
    _busca.dispose();
    super.dispose();
  }

  Future<void> _abrir(Servico s) async {
    final reservou = await Navigator.push<bool>(
      context,
      MaterialPageRoute<bool>(builder: (_) => Detalhes(servico: s)),
    );
    if (reservou == true) widget.onIrPara(2);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([catalogo, _busca]),
      builder: (context, _) {
        final termo = _busca.text.trim().toLowerCase();
        final servicos = catalogo.todos
            .where((s) => termo.isEmpty || s.nome.toLowerCase().contains(termo))
            .toList();

        return RefreshIndicator(
          color: Cores.verde,
          backgroundColor: Cores.superficie,
          onRefresh: catalogo.carregar,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(10, 10, 10, 120),
            children: [
              SearchNearbyWidget(controller: _busca, hintText: 'Procurar serviço'),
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
                  title: 'Todos os serviços',
                  emptyText: termo.isEmpty ? 'Ainda não há serviços.' : 'Nenhum serviço com “${_busca.text.trim()}”.',
                  items: [
                    for (final s in servicos)
                      ServiceItem(
                        horizontal: false,
                        name: s.nome,
                        price: s.preco,
                        priceLabel: s.precoTexto,
                        subtitle: s.duracaoTexto,
                        payload: s,
                      ),
                  ],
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
