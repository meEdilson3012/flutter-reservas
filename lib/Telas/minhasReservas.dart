import 'package:barber/Componentes/dataselector.dart';
import 'package:barber/Componentes/inicial.dart';
import 'package:barber/Componentes/reservaCard.dart';
import 'package:barber/Dados/api.dart';
import 'package:barber/Dados/config.dart';
import 'package:barber/Dados/estado.dart';
import 'package:barber/Dados/modelos.dart';
import 'package:flutter/material.dart';

class MinhasReservasTela extends StatefulWidget {
  final ValueChanged<int> onIrPara;
  final bool ativo;
  const MinhasReservasTela({super.key, required this.onIrPara, this.ativo = false});

  @override
  State<MinhasReservasTela> createState() => _MinhasReservasTelaState();
}

class _MinhasReservasTelaState extends State<MinhasReservasTela> {
  @override
  void didUpdateWidget(covariant MinhasReservasTela old) {
    super.didUpdateWidget(old);
    if (widget.ativo && !old.ativo) repositorio.atualizar();
  }

  void _aviso(String texto) {
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texto)));
  }

  /// PUT /edit-reserva/{id}/{novaData} — só funciona para reservas no estado "reservado".
  Future<void> _remarcar(Reserva r) async {
    DateTime novo = hojeSemHora();
    final ok = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: Cores.superficie,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Remarcar ${r.servico.nome}',
                  style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
              const SizedBox(height: 14),
              HorizontalDateSelector(onDateSelected: (d) => novo = DateTime(d.year, d.month, d.day)),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(ctx, true),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Cores.verde,
                    foregroundColor: Cores.verdeEscuro,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
                  ),
                  child: const Text('Confirmar nova data', style: TextStyle(fontWeight: FontWeight.w700)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (ok != true) return;
    try {
      await api.remarcar(r.id, novo);
      await repositorio.atualizar();
      _aviso('Reserva remarcada para ${descreverDia(novo).toLowerCase()}.');
    } on ApiException catch (e) {
      _aviso(e.mensagem);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: repositorio,
      builder: (context, _) {
        final lista = repositorio.lista;
        return RefreshIndicator(
          color: Cores.verde,
          backgroundColor: Cores.superficie,
          onRefresh: repositorio.atualizar,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 120),
            children: [
              const Text('As minhas reservas',
                  style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w700)),
              const SizedBox(height: 14),
              if (repositorio.erro != null && lista.isEmpty)
                EstadoMensagem(
                  icone: Icons.cloud_off,
                  titulo: 'Não foi possível carregar as reservas',
                  texto: repositorio.erro,
                  acao: 'Tentar de novo',
                  onAcao: repositorio.atualizar,
                )
              else if (repositorio.carregando && lista.isEmpty)
                const EstadoCarregando()
              else if (lista.isEmpty)
                EstadoMensagem(
                  icone: Icons.event_busy,
                  titulo: 'Ainda não tem reservas',
                  texto: 'Escolha um serviço e deslize para reservar.',
                  acao: 'Ver serviços',
                  onAcao: () => widget.onIrPara(1),
                )
              else
                for (final r in lista) ...[
                  ReservaCard(
                    reserva: r,
                    posicao: repositorio.posicao[r.id],
                    cadeira: repositorio.cadeira[r.id],
                    onRemarcar: r.estado == 'reservado' ? () => _remarcar(r) : null,
                  ),
                  const SizedBox(height: 12),
                ],
            ],
          ),
        );
      },
    );
  }
}
