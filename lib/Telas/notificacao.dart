import 'package:barber/Componentes/inicial.dart';
import 'package:barber/Dados/config.dart';
import 'package:barber/Dados/estado.dart';
import 'package:barber/Dados/modelos.dart';
import 'package:flutter/material.dart';

/// Avisos construídos a partir do estado das reservas (sem push; atualiza a cada poucos segundos).
class NotificacaoTela extends StatelessWidget {
  const NotificacaoTela({super.key});

  int _prioridade(String estado) => estado == 'acontecendo' ? 0 : estado == 'reservado' ? 1 : 2;

  (IconData, Color, String, String) _aviso(Reserva r) {
    final cad = repositorio.cadeira[r.id];
    final pos = repositorio.posicao[r.id];
    switch (r.estado) {
      case 'acontecendo':
        return (
          Icons.notifications_active,
          Cores.ocre,
          'É a sua vez!',
          cad != null
              ? '${r.servico.nome}: dirija-se à cadeira $cad.'
              : '${r.servico.nome}: dirija-se à barbearia.'
        );
      case 'reservado':
        return (
          Icons.hourglass_top,
          Cores.azul,
          'Reserva confirmada',
          '${r.servico.nome} · ${descreverDia(r.dia)}${pos != null ? ' · posição $pos na fila' : ''}.'
        );
      case 'terminado':
        return (Icons.check_circle_outline, Cores.verde, 'Atendimento concluído', '${r.servico.nome} · ${descreverDia(r.dia)}.');
      case 'cancelado':
        return (Icons.cancel_outlined, Cores.vermelho, 'Reserva cancelada', '${r.servico.nome} · ${descreverDia(r.dia)}.');
      default:
        return (Icons.info_outline, Cores.textoSuave, rotuloEstado[r.estado] ?? r.estado, '${r.servico.nome} · ${descreverDia(r.dia)}.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: const Text('Notificações'),
      ),
      body: ListenableBuilder(
        listenable: repositorio,
        builder: (context, _) {
          final lista = [...repositorio.lista]
            ..sort((a, b) {
              final c = _prioridade(a.estado).compareTo(_prioridade(b.estado));
              return c != 0 ? c : b.id.compareTo(a.id);
            });
          return RefreshIndicator(
            color: Cores.verde,
            backgroundColor: Cores.superficie,
            onRefresh: repositorio.atualizar,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              children: [
                if (lista.isEmpty)
                  const EstadoMensagem(
                    icone: Icons.notifications_none,
                    titulo: 'Sem notificações',
                    texto: 'Quando fizer uma reserva, os avisos da fila aparecem aqui.',
                  )
                else
                  for (final r in lista) ...[
                    Builder(builder: (_) {
                      final (icone, cor, titulo, texto) = _aviso(r);
                      return Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Cores.superficie,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: Cores.borda),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(icone, color: cor),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(titulo,
                                      style: const TextStyle(
                                          color: Colors.white, fontWeight: FontWeight.w600, fontSize: 15)),
                                  const SizedBox(height: 3),
                                  Text(texto,
                                      style: const TextStyle(color: Cores.textoSuave, fontSize: 13, height: 1.35)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                    const SizedBox(height: 10),
                  ],
              ],
            ),
          );
        },
      ),
    );
  }
}
