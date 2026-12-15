import 'package:barber/Componentes/inicial.dart';
import 'package:barber/Dados/config.dart';
import 'package:barber/Dados/sessao.dart';
import 'package:barber/Telas/login.dart';
import 'package:barber/Telas/onboarding.dart';
import 'package:barber/Telas/paginaInicial.dart';
import 'package:flutter/material.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: Config.nomeBarbearia,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: Colors.black,
        colorScheme: ColorScheme.fromSeed(seedColor: Cores.verde, brightness: Brightness.dark),
      ),
      home: const Raiz(),
    );
  }
}

/// Decide entre o login e a tela principal conforme a sessão.
class Raiz extends StatefulWidget {
  const Raiz({super.key});

  @override
  State<Raiz> createState() => _RaizState();
}

class _RaizState extends State<Raiz> {
  @override
  void initState() {
    super.initState();
    sessao.carregar();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: sessao,
      builder: (context, _) {
        if (!sessao.carregada) {
          return const Scaffold(backgroundColor: Colors.black, body: EstadoCarregando());
        }
        if (!sessao.onboardingVisto) return const OnboardingTela();
        return sessao.autenticado ? const PaginaInicial() : const LoginTela();
      },
    );
  }
}
