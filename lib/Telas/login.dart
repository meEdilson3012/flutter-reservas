import 'package:barber/Componentes/inicial.dart';
import 'package:barber/Dados/api.dart';
import 'package:barber/Dados/config.dart';
import 'package:barber/Telas/registro.dart';
import 'package:flutter/material.dart';

class LoginTela extends StatefulWidget {
  const LoginTela({super.key});

  @override
  State<LoginTela> createState() => _LoginTelaState();
}

class _LoginTelaState extends State<LoginTela> {
  final _login = TextEditingController();
  final _senha = TextEditingController();
  bool _carregando = false;
  bool _verSenha = false;
  String? _erro;

  @override
  void dispose() {
    _login.dispose();
    _senha.dispose();
    super.dispose();
  }

  Future<void> _entrar() async {
    if (_login.text.trim().isEmpty || _senha.text.isEmpty) {
      setState(() => _erro = 'Preencha o nome e a senha.');
      return;
    }
    setState(() {
      _carregando = true;
      _erro = null;
    });
    try {
      await api.login(_login.text.trim(), _senha.text);
      // Ao entrar, a Raiz troca automaticamente para a tela principal.
    } on ApiException catch (e) {
      if (mounted) setState(() => _erro = e.mensagem);
    } finally {
      if (mounted) setState(() => _carregando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),

            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Bem-vindo à ${Config.nomeBarbearia}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white, fontSize: 18),
                  ),
                  Center(
                    child: Container(
                      width: 72,
                      height: 72,
                      decoration: const BoxDecoration(color: Cores.verde, shape: BoxShape.circle),
                      child: const Icon(Icons.content_cut, color: Cores.verdeEscuro, size: 34),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    Config.nomeBarbearia,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Entre para marcar o seu atendimento.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Cores.textoSuave, fontSize: 14),
                  ),
                  const SizedBox(height: 28),
                  TextField(
                    controller: _login,
                    style: const TextStyle(color: Colors.white),
                    textInputAction: TextInputAction.next,
                    autocorrect: false,
                    decoration: decoracaoCampo('Nome', Icons.person_outline),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: _senha,
                    obscureText: !_verSenha,
                    style: const TextStyle(color: Colors.white),
                    onSubmitted: (_) => _entrar(),
                    decoration: decoracaoCampo(
                      'Senha',
                      Icons.lock_outline,
                      sufixo: IconButton(
                        icon: Icon(_verSenha ? Icons.visibility_off : Icons.visibility,
                            color: Cores.textoSuave),
                        onPressed: () => setState(() => _verSenha = !_verSenha),
                      ),
                    ),
                  ),
                  if (_erro != null) ...[
                    const SizedBox(height: 14),
                    Text(_erro!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Cores.vermelho, fontSize: 14)),
                  ],
                  const SizedBox(height: 22),
                  SizedBox(
                    height: 56,
                    child: ElevatedButton(
                      onPressed: _carregando ? null : _entrar,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Cores.verde,
                        foregroundColor: Cores.verdeEscuro,
                        disabledBackgroundColor: const Color(0xFF1F5A17),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
                      ),
                      child: _carregando
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(strokeWidth: 2.5, color: Cores.verdeEscuro),
                            )
                          : const Text('Entrar',
                              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: _carregando
                        ? null
                        : () => Navigator.push<void>(
                              context,
                              MaterialPageRoute<void>(builder: (_) => const RegistroTela()),
                            ),
                    child: const Text('Ainda não tem conta? Criar conta',
                        style: TextStyle(color: Cores.verde, fontWeight: FontWeight.w600)),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
