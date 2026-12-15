import 'dart:async';
import 'dart:convert';
import 'package:barber/Dados/config.dart';
import 'package:barber/Dados/modelos.dart';
import 'package:barber/Dados/sessao.dart';
import 'package:http/http.dart' as http;

class ApiException implements Exception {
  final String mensagem;
  final int? status;
  const ApiException(this.mensagem, [this.status]);
  @override
  String toString() => mensagem;
}

/// Cliente do Spring Boot `reserva`. Um método por endpoint usado pelo app.
class ApiClient {
  Uri _u(String caminho) => Uri.parse('${Config.apiUrl}$caminho');

  Map<String, String> get _cab => {
        'Content-Type': 'application/json',
        if (sessao.token != null) 'Authorization': 'Bearer ${sessao.token}',
      };

  Future<http.Response> _enviar(Future<http.Response> Function() pedido, {bool autenticado = true}) async {
    if (autenticado && sessao.token != null && sessao.tokenExpirado) {
      await sessao.sair();
      throw const ApiException('A sua sessão expirou. Entre novamente.', 401);
    }
    final http.Response r;
    try {
      r = await pedido().timeout(const Duration(seconds: 15));
    } on TimeoutException {
      throw const ApiException('O servidor demorou a responder. Tente de novo.');
    } catch (_) {
      throw const ApiException('Sem ligação ao servidor. Verifique a internet e o endereço da API.');
    }
    if (r.statusCode == 401 && autenticado) {
      await sessao.sair();
      throw const ApiException('A sua sessão expirou. Entre novamente.', 401);
    }
    if (r.statusCode >= 400) {
      throw ApiException(
        r.statusCode == 403
            ? 'Sem permissão para esta ação.'
            : 'O servidor recusou o pedido. Tente novamente.',
        r.statusCode,
      );
    }
    return r;
  }

  dynamic _json(http.Response r) => jsonDecode(utf8.decode(r.bodyBytes));

  List<T> _lista<T>(http.Response r, T Function(Map<String, dynamic>) f) {
    final j = _json(r);
    return j is List ? j.map((e) => f(e as Map<String, dynamic>)).toList() : <T>[];
  }

  // ---- Login: POST /usuario/login ----
  Future<void> login(String login, String senha) async {
    try {
      final r = await _enviar(
        () => http.post(_u('/usuario/login'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'login': login, 'senha': senha})),
        autenticado: false,
      );
      final j = _json(r) as Map<String, dynamic>;
      await sessao.entrar(j['token'] as String, (j['login'] ?? login) as String);
    } on ApiException catch (e) {
      // Credenciais erradas chegam como 403/500 conforme a configuração do Spring.
      if (e.status != null) throw const ApiException('Login ou senha incorretos.');
      rethrow;
    }
  }

  // ---- Registo: POST /usuario/registrar (endpoint do patch do backend) ----
  /// Cria a conta (função "cliente") e entra logo a seguir.
  Future<void> registrar(String nome, String senha) async {
    try {
      await _enviar(
        () => http.post(_u('/usuario/criar-usuario-comun'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'login': nome, 'senha': senha})),
        autenticado: false,
      );
    } on ApiException catch (e) {
      if (e.status == 409) throw const ApiException('Esse nome já está em uso. Escolha outro.');
      if (e.status == 404 || e.status == 403) {
        throw const ApiException('O servidor ainda não permite criar contas. Aplique o patch do backend.');
      }
      if (e.status != null) throw const ApiException('Não foi possível criar a conta. Tente de novo.');
      rethrow;
    }
    await login(nome, senha);
  }

  // ---- Serviços ----
  Future<List<Servico>> servicos() async {
    final r = await _enviar(() => http.get(_u('/servico/listar-servicos'), headers: _cab));
    return _lista(r, Servico.fromJson);
  }

  Future<List<Servico>> servicosPorPreco(double min, double max) async {
    final r = await _enviar(
        () => http.get(_u('/servico/procurar-servico-pelo-range/$min/$max'), headers: _cab));
    return _lista(r, Servico.fromJson);
  }

  // ---- Reservas ----
  Future<List<Reserva>> reservas() async {
    final r = await _enviar(() => http.get(_u('/reserva-cadeiras/listar-reservas'), headers: _cab));
    return _lista(r, Reserva.fromJson);
  }

  /// Só devolve as reservas ainda no estado "reservado" para a data (a fila do dia).
  Future<List<Reserva>> reservasPorData(String data) async {
    final r = await _enviar(
        () => http.get(_u('/reserva-cadeiras/procurar-reserva-por-data/$data'), headers: _cab));
    return _lista(r, Reserva.fromJson);
  }

  /// POST /add-reserva. O backend original responde só "Feita com sucesso" (sem id);
  /// nesse caso descobrimos o id comparando a fila antes e depois.
  Future<int?> criarReserva(Servico s, DateTime dia) async {
    final data = formatarData(dia);
    final antes = (await reservasPorData(data)).map((x) => x.id).toSet();
    final r = await _enviar(() => http.post(_u('/reserva-cadeiras/add-reserva'),
        headers: _cab,
        body: jsonEncode({
          'servicos': {'nome': s.nome},
          'dataReserva': data,
        })));
    try {
      final j = _json(r);
      if (j is Map && j['id'] != null) return (j['id'] as num).toInt();
    } catch (_) {/* resposta em texto simples */}
    final depois = await reservasPorData(data);
    final novas = depois.where((x) => !antes.contains(x.id) && x.servico.id == s.id).toList()
      ..sort((a, b) => a.id.compareTo(b.id));
    return novas.isEmpty ? null : novas.last.id;
  }

  /// PUT /edit-reserva/{id}/{novaData}
  Future<void> remarcar(int id, DateTime novaData) async {
    await _enviar(() => http.put(_u('/reserva-cadeiras/edit-reserva/$id/${formatarData(novaData)}'),
        headers: _cab));
  }

  /// reservaId -> número da cadeira, para quem está em atendimento.
  /// Usa /listar-atendimentos (patch do backend); sem ele devolve vazio.
  Future<Map<int, int>> cadeirasEmAtendimento() async {
    try {
      final r = await _enviar(
          () => http.get(_u('/reserva-cadeiras/listar-atendimentos'), headers: _cab));
      final mapa = <int, int>{};
      final j = _json(r);
      if (j is List) {
        for (final a in j) {
          final m = a as Map<String, dynamic>;
          final res = m['reservas'] as Map<String, dynamic>?;
          final cad = m['cadeiras'] as Map<String, dynamic>?;
          if (res != null && cad != null && res['estado'] == 'acontecendo') {
            mapa[(res['id'] as num).toInt()] = (cad['numero'] as num).toInt();
          }
        }
      }
      return mapa;
    } catch (_) {
      return {};
    }
  }
}

final api = ApiClient();
