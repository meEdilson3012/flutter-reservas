import 'dart:async';
import 'package:barber/Componentes/AppBarr.dart';
import 'package:barber/Componentes/appButtom.dart';
import 'package:barber/Dados/config.dart';
import 'package:barber/Dados/estado.dart';
import 'package:barber/Dados/sessao.dart';
import 'package:barber/Telas/home.dart';
import 'package:barber/Telas/minhasReservas.dart';
import 'package:barber/Telas/notificacao.dart';
import 'package:barber/Telas/services.dart';
import 'package:flutter/material.dart';

/// Tela principal: barra superior, barra inferior e as três abas.
class PaginaInicial extends StatefulWidget {
  const PaginaInicial({super.key});

  @override
  State<PaginaInicial> createState() => _PaginaInicialState();
}

class _PaginaInicialState extends State<PaginaInicial> {
  int _indice = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    repositorio.atualizar();
    catalogo.carregar();
    // Atualiza a fila e o estado das reservas de tempos a tempos.
    _timer = Timer.periodic(Config.intervaloAtualizacao, (_) => repositorio.atualizar());
  }

  @override
  void dispose() {
    _timer?.cancel();
    repositorio.limpar();
    super.dispose();
  }

  void _irPara(int i) => setState(() => _indice = i);

  void _abrirPerfil() {
    showModalBottomSheet<void>(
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
              Text(sessao.login ?? '',
                  style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              const Text('Sessão iniciada', style: TextStyle(color: Cores.textoSuave)),
              const SizedBox(height: 16),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.slideshow, color: Cores.verde),
                title: const Text('Ver introdução', style: TextStyle(color: Colors.white)),
                onTap: () {
                  Navigator.pop(ctx);
                  sessao.reverOnboarding();
                },
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.logout, color: Cores.vermelho),
                title: const Text('Terminar sessão', style: TextStyle(color: Colors.white)),
                onTap: () {
                  Navigator.pop(ctx);
                  sessao.sair();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([sessao, repositorio]),
      builder: (context, _) => Scaffold(
        backgroundColor: Colors.black,
        extendBody: true,
        appBar: CustomGreetingAppBar(
          userName: sessao.login ?? '',
          subtitle: Config.nomeBarbearia,
          avatarUrl: '',
          hasUnreadNotifications: repositorio.temNovidade,
          onAvatarTap: _abrirPerfil,
          onNotificationTap: () => Navigator.push(
            context,
            MaterialPageRoute<void>(builder: (_) => const NotificacaoTela()),
          ),
          onAddTap: () => _irPara(1),
        ),
        body: IndexedStack(
          index: _indice,
          children: [
            Home(onIrPara: _irPara, ativo: _indice == 0),
            Service(onIrPara: _irPara),
            MinhasReservasTela(onIrPara: _irPara, ativo: _indice == 2),
          ],
        ),
        bottomNavigationBar: FloatingPillBottomBar(currentIndex: _indice, onTap: _irPara),
      ),
    );
  }
}
