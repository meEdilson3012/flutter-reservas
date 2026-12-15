import 'package:barber/Dados/config.dart';
import 'package:barber/Dados/modelos.dart';
import 'package:flutter/material.dart';

class ReservaCard extends StatelessWidget {
  final Reserva reserva;
  final int? posicao;      // posição na fila (só estado "reservado")
  final int? cadeira;      // cadeira atual (só estado "acontecendo")
  final VoidCallback? onTap;
  final VoidCallback? onRemarcar;

  const ReservaCard({
    super.key,
    required this.reserva,
    this.posicao,
    this.cadeira,
    this.onTap,
    this.onRemarcar,
  });

  (Color, Color) _cores() {
    switch (reserva.estado) {
      case 'acontecendo':
        return (const Color(0xFF3A2D0B), Cores.ocre);
      case 'terminado':
        return (const Color(0xFF0F2E0B), Cores.verde);
      case 'cancelado':
        return (const Color(0xFF3A1511), Cores.vermelho);
      case 'reservado':
      case 'proximo':
        return (const Color(0xFF1B2A44), Cores.azul);
      default:
        return (const Color(0xFF2A2A30), Cores.textoSuave);
    }
  }

  String? _linhaExtra() {
    if (reserva.estado == 'acontecendo') {
      return cadeira != null ? 'É a sua vez! Dirija-se à cadeira $cadeira.' : 'É a sua vez! Dirija-se à barbearia.';
    }
    if (reserva.estado == 'reservado' && posicao != null) {
      return posicao == 1 ? 'É o próximo da fila.' : 'Posição $posicao na fila.';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final (fundo, texto) = _cores();
    final extra = _linhaExtra();

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Cores.superficie,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Cores.borda),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    reserva.servico.nome,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w600),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: fundo, borderRadius: BorderRadius.circular(20)),
                  child: Text(
                    rotuloEstado[reserva.estado] ?? reserva.estado,
                    style: TextStyle(color: texto, fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.calendar_today_outlined, color: Cores.textoSuave, size: 15),
                const SizedBox(width: 6),
                Text(descreverDia(reserva.dia),
                    style: const TextStyle(color: Cores.textoSuave, fontSize: 13)),
                if (reserva.servico.duracao > 0) ...[
                  const SizedBox(width: 12),
                  const Icon(Icons.schedule, color: Cores.textoSuave, size: 15),
                  const SizedBox(width: 6),
                  Text(reserva.servico.duracaoTexto,
                      style: const TextStyle(color: Cores.textoSuave, fontSize: 13)),
                ],
                const Spacer(),
                Text(reserva.servico.precoTexto,
                    style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w700)),
              ],
            ),
            if (extra != null) ...[
              const SizedBox(height: 10),
              Text(extra, style: TextStyle(color: texto, fontSize: 14, fontWeight: FontWeight.w600)),
            ],
            if (onRemarcar != null) ...[
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: onRemarcar,
                icon: const Icon(Icons.event_repeat, size: 18),
                label: const Text('Remarcar'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Cores.verde,
                  side: const BorderSide(color: Cores.borda),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
