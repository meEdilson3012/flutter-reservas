import 'package:barber/Componentes/barberInfo.dart';
import 'package:barber/Componentes/buttonSemIcone.dart';
import 'package:barber/Componentes/dataselector.dart';
import 'package:barber/Componentes/parteDeCimaDetalhes.dart';
import 'package:barber/Dados/api.dart';
import 'package:barber/Dados/config.dart';
import 'package:barber/Dados/estado.dart';
import 'package:barber/Dados/modelos.dart';
import 'package:barber/Dados/sessao.dart';
import 'package:flutter/material.dart';

class Detalhes extends StatefulWidget {
  final Servico servico;
  const Detalhes({super.key, required this.servico});

  @override
  State<Detalhes> createState() => _DetalhesState();
}

class _DetalhesState extends State<Detalhes> {
  DateTime _dia = hojeSemHora();
  int _slide = 0; // muda para repor o botão de deslizar depois de um erro
  List<Reserva> _fila = [];
  bool _carregandoFila = true;

  @override
  void initState() {
    super.initState();
    _carregarFila();
  }

  /// Quantas pessoas já estão na fila para o dia escolhido.
  Future<void> _carregarFila() async {
    setState(() => _carregandoFila = true);
    try {
      final l = await api.reservasPorData(formatarData(_dia));
      if (mounted) setState(() => _fila = l);
    } on ApiException {
      if (mounted) setState(() => _fila = []);
    } finally {
      if (mounted) setState(() => _carregandoFila = false);
    }
  }

  String _textoFila() {
    final n = _fila.length;
    final quando = _dia == hojeSemHora() ? 'hoje' : 'nesse dia';
    if (n == 0) return 'Ninguém na fila $quando. Seria o primeiro!';
    return n == 1 ? '1 pessoa à frente $quando.' : '$n pessoas à frente $quando.';
  }

  Future<void> _reservar() async {
    try {
      final id = await api.criarReserva(widget.servico, _dia); // POST /add-reserva
      if (id != null) await sessao.adicionarReserva(id);
      await repositorio.atualizar();
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: Cores.superficie,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: const Text('Reserva feita', style: TextStyle(color: Colors.white)),
          content: Text(
            id == null
                ? '${widget.servico.nome} · ${descreverDia(_dia)}.\nA reserva foi registada, mas não conseguimos associá-la a este dispositivo.'
                : '${widget.servico.nome} · ${descreverDia(_dia)}.\nAcompanhe a sua posição na fila no separador Reservas.',
            style: const TextStyle(color: Cores.textoSuave, height: 1.4),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Ver as minhas reservas',
                  style: TextStyle(color: Cores.verde, fontWeight: FontWeight.w700)),
            ),
          ],
        ),
      );
      if (mounted) Navigator.pop(context, true);
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.mensagem)));
      setState(() => _slide++);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.servico;
    return Scaffold(
      backgroundColor: Colors.black,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 300,
              decoration: BoxDecoration(
                color: Cores.superficie,
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(30),
                  bottomRight: Radius.circular(30),
                ),
                image: DecorationImage(
                  image: const NetworkImage(Config.imagemCapa),
                  fit: BoxFit.cover,
                  onError: (_, __) {},
                ),
              ),
              child: Align(
                alignment: Alignment.topCenter,
                child: BarberDetailsHeaderBanner(
                  title: 'Detalhes',
                  onBack: () => Navigator.pop(context),
                  onShare: () {},
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  BarberShopInfoCard(
                    title: s.nome,
                    address: s.duracaoTexto,
                    addressIcon: Icons.schedule,
                    price: s.precoTexto,
                    description: s.descricao,
                  ),
                  const SizedBox(height: 28),
                  const Text('Escolha o dia',
                      style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 12),
                  HorizontalDateSelector(
                    onDateSelected: (d) {
                      _dia = DateTime(d.year, d.month, d.day);
                      _carregarFila();
                    },
                  ),
                  const SizedBox(height: 14),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      color: Cores.superficie,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Cores.borda),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.calendar_today_outlined, color: Cores.verde, size: 18),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(descreverDia(_dia),
                                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                              const SizedBox(height: 2),
                              Text(
                                _carregandoFila ? 'A verificar a fila…' : _textoFila(),
                                style: const TextStyle(color: Cores.textoSuave, fontSize: 13),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'A reserva é para o dia. Os atendimentos seguem a ordem da fila.',
                    style: TextStyle(color: Cores.textoSuave, fontSize: 12),
                  ),
                  const SizedBox(height: 24),
                  GetStartedSlideButtonSemIcone(
                    key: ValueKey(_slide),
                    text: 'Deslize para reservar',
                    onComplete: _reservar,
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
