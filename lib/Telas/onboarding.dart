import 'package:barber/Dados/config.dart';
import 'package:barber/Dados/sessao.dart';
import 'package:flutter/material.dart';

class _Pagina {
  final IconData icone;
  final String titulo;
  final String texto;
  const _Pagina(this.icone, this.titulo, this.texto);
}

const _paginas = [
  _Pagina(
    Icons.content_cut,
    'Escolha o seu serviço',
    'Veja os cortes e tratamentos disponíveis, com preço e duração, e escolha o que precisa.',
  ),
  _Pagina(
    Icons.event_available,
    'Reserve o seu dia',
    'Escolha o dia que lhe convém e deslize para confirmar. Rápido e sem filas de espera ao telefone.',
  ),
  _Pagina(
    Icons.notifications_active_outlined,
    'Acompanhe a sua vez',
    'Veja a sua posição na fila e a cadeira onde será atendido, e remarque se mudar de planos.',
  ),
];

/// Introdução mostrada uma só vez a quem abre o app pela primeira vez.
class OnboardingTela extends StatefulWidget {
  const OnboardingTela({super.key});

  @override
  State<OnboardingTela> createState() => _OnboardingTelaState();
}

class _OnboardingTelaState extends State<OnboardingTela> {
  final _controlador = PageController();
  int _atual = 0;

  bool get _ultima => _atual == _paginas.length - 1;

  @override
  void dispose() {
    _controlador.dispose();
    super.dispose();
  }

  void _concluir() => sessao.marcarOnboardingVisto();

  void _seguinte() {
    if (_ultima) {
      _concluir();
    } else {
      _controlador.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 8, 8, 0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        Config.nomeBarbearia,
                        style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700),
                      ),
                      Visibility(
                        visible: !_ultima,
                        maintainSize: true,
                        maintainAnimation: true,
                        maintainState: true,
                        child: TextButton(
                          onPressed: _concluir,
                          child: const Text('Saltar', style: TextStyle(color: Cores.textoSuave)),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: PageView.builder(
                    controller: _controlador,
                    itemCount: _paginas.length,
                    onPageChanged: (i) => setState(() => _atual = i),
                    itemBuilder: (_, i) => _PaginaView(_paginas[i]),
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (int i = 0; i < _paginas.length; i++)
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: i == _atual ? 26 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: i == _atual ? Cores.verde : Cores.borda,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 28, 24, 28),
                  child: SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: _seguinte,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Cores.verde,
                        foregroundColor: Cores.verdeEscuro,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
                      ),
                      child: Text(
                        _ultima ? 'Começar' : 'Seguinte',
                        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PaginaView extends StatelessWidget {
  final _Pagina pagina;
  const _PaginaView(this.pagina);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 168,
            height: 168,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Cores.superficie,
              border: Border.all(color: Cores.verde, width: 2),
            ),
            child: Icon(pagina.icone, color: Cores.verde, size: 76),
          ),
          const SizedBox(height: 40),
          Text(
            pagina.titulo,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 14),
          Text(
            pagina.texto,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Cores.textoSuave, fontSize: 16, height: 1.45),
          ),
        ],
      ),
    );
  }
}
