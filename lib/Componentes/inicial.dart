import 'package:barber/Dados/config.dart';
import 'package:flutter/material.dart';

/// Widgets de estado partilhados pelas telas.
class EstadoCarregando extends StatelessWidget {
  const EstadoCarregando({super.key});

  @override
  Widget build(BuildContext context) => const Padding(
        padding: EdgeInsets.all(40),
        child: Center(child: CircularProgressIndicator(color: Cores.verde)),
      );
}

class EstadoMensagem extends StatelessWidget {
  final IconData icone;
  final String titulo;
  final String? texto;
  final String? acao;
  final VoidCallback? onAcao;

  const EstadoMensagem({
    super.key,
    required this.icone,
    required this.titulo,
    this.texto,
    this.acao,
    this.onAcao,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 40),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icone, color: Cores.textoSuave, size: 44),
          const SizedBox(height: 14),
          Text(
            titulo,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w600),
          ),
          if (texto != null) ...[
            const SizedBox(height: 6),
            Text(
              texto!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Cores.textoSuave, fontSize: 14, height: 1.4),
            ),
          ],
          if (acao != null) ...[
            const SizedBox(height: 14),
            TextButton(
              onPressed: onAcao,
              child: Text(acao!, style: const TextStyle(color: Cores.verde, fontWeight: FontWeight.w600)),
            ),
          ],
        ],
      ),
    );
  }
}

/// Estilo dos campos de texto (login e registo).
InputDecoration decoracaoCampo(String rotulo, IconData icone, {Widget? sufixo}) => InputDecoration(
      labelText: rotulo,
      labelStyle: const TextStyle(color: Cores.textoSuave),
      prefixIcon: Icon(icone, color: Cores.textoSuave),
      suffixIcon: sufixo,
      filled: true,
      fillColor: Cores.superficie,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: Cores.borda),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: Cores.borda),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: Cores.verde, width: 1.5),
      ),
    );
