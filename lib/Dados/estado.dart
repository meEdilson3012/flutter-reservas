import 'dart:async';
import 'package:barber/Dados/api.dart';
import 'package:barber/Dados/modelos.dart';
import 'package:barber/Dados/sessao.dart';
import 'package:flutter/foundation.dart';

/// Catálogo de serviços (GET /servico/listar-servicos).
class Catalogo extends ChangeNotifier {
  List<Servico> todos = [];
  bool carregando = false;
  String? erro;

  Future<void> carregar() async {
    carregando = true;
    notifyListeners();
    try {
      todos = await api.servicos();
      erro = null;
    } on ApiException catch (e) {
      erro = e.mensagem;
    }
    carregando = false;
    notifyListeners();
  }
}

/// Reservas feitas neste dispositivo, com a posição na fila e a cadeira.
class RepositorioReservas extends ChangeNotifier {
  List<Reserva> lista = [];
  Map<int, int> posicao = {};
  Map<int, int> cadeira = {};
  bool carregando = false;
  String? erro;

  /// Há uma reserva a ser atendida agora: mostra o ponto de notificação.
  bool get temNovidade => lista.any((r) => r.estado == 'acontecendo');

  /// A reserva mais relevante: a que está em atendimento ou a próxima por data.
  Reserva? get principal {
    final em = lista.where((r) => r.estado == 'acontecendo');
    if (em.isNotEmpty) return em.first;
    final ativas = lista.where((r) => r.estado == 'reservado').toList()
      ..sort((a, b) {
        final c = a.data.compareTo(b.data);
        return c != 0 ? c : a.id.compareTo(b.id);
      });
    return ativas.isEmpty ? null : ativas.first;
  }

  void limpar() {
    lista = [];
    posicao = {};
    cadeira = {};
    erro = null;
  }

  Future<void> atualizar() async {
    if (!sessao.autenticado) return;
    carregando = true;
    notifyListeners();
    try {
      final todas = await api.reservas();
      final minhas = sessao.reservas.toSet();
      lista = todas.where((r) => minhas.contains(r.id)).toList()..sort((a, b) => b.id.compareTo(a.id));
      posicao = {
        for (final r in lista.where((r) => r.estado == 'reservado'))
          r.id: todas.where((o) => o.data == r.data && o.estado == 'reservado' && o.id <= r.id).length,
      };
      cadeira = await api.cadeirasEmAtendimento();
      erro = null;
    } on ApiException catch (e) {
      erro = e.mensagem;
    }
    carregando = false;
    notifyListeners();
  }
}

final catalogo = Catalogo();
final repositorio = RepositorioReservas();
