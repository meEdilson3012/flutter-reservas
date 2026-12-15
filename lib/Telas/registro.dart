import 'package:barber/Componentes/inicial.dart';
import 'package:barber/Dados/api.dart';
import 'package:barber/Dados/config.dart';
import 'package:flutter/material.dart';

/// Criar conta com nome e senha. Ao terminar, o utilizador entra logo no app.
class RegistroTela extends StatefulWidget {
  const RegistroTela({super.key});

  @override
  State<RegistroTela> createState() => _RegistroTelaState();
}

class _RegistroTelaState extends State<RegistroTela> {
  final _nome = TextEditingController();
  final _senha = TextEditingController();
  final _confirmar = TextEditingController();
  bool _carregando = false;
  bool _verSenha = false;
  String? _erro;

  @override
  void dispose() {
    _nome.dispose();
    _senha.dispose();
    _confirmar.dispose();
    super.dispose();
  }

  String? _validar() {
    if (_nome.text.trim().length < 3) return 'O nome deve ter pelo menos 3 caracteres.';
    if (_senha.text.length < 6) return 'A senha deve ter pelo menos 6 caracteres.';
    if (_senha.text != _confirmar.text) return 'As senhas não coincidem.';
    return null;
  }

  Future<void> _criar() async {
    final problema = _validar();
    if (problema != null) {
      setState(() => _erro = problema);
      return;
    }
    setState(() {
      _carregando = true;
      _erro = null;
    });
    try {
      await api.registrar(_nome.text.trim(), _senha.text);
      // A sessão já está iniciada: fecha o registo para a Raiz mostrar o app.
      if (mounted) Navigator.of(context).popUntil((r) => r.isFirst);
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
      appBar: AppBar(backgroundColor: Colors.black, foregroundColor: Colors.white),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Criar conta',
                    style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Escolha um nome e uma senha para marcar os seus atendimentos.',
                    style: TextStyle(color: Cores.textoSuave, fontSize: 14, height: 1.4),
                  ),
                  const SizedBox(height: 28),
                  TextField(
                    controller: _nome,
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
                    textInputAction: TextInputAction.next,
                    decoration: decoracaoCampo(
                      'Senha',
                      Icons.lock_outline,
                      sufixo: IconButton(
                        icon: Icon(_verSenha ? Icons.visibility_off : Icons.visibility, color: Cores.textoSuave),
                        onPressed: () => setState(() => _verSenha = !_verSenha),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: _confirmar,
                    obscureText: !_verSenha,
                    style: const TextStyle(color: Colors.white),
                    onSubmitted: (_) => _criar(),
                    decoration: decoracaoCampo('Confirmar senha', Icons.lock_outline),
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
                      onPressed: _carregando ? null : _criar,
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
                          : const Text('Criar conta',
                              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: _carregando ? null : () => Navigator.pop(context),
                    child: const Text('Já tenho conta', style: TextStyle(color: Cores.verde)),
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
