import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Guarda o token JWT e os ids das reservas feitas neste dispositivo.
/// (O backend não associa reservas a clientes, por isso o app lembra as suas.)
class Sessao extends ChangeNotifier {
  String? token;
  String? login;
  List<int> reservas = [];
  bool carregada = false;
  bool onboardingVisto = false;

  bool get autenticado => token != null && !tokenExpirado;

  /// O backend dá o JWT por 2 h; um token expirado causa erro 500, por isso verificamos antes de enviar.
  bool get tokenExpirado {
    final t = token;
    if (t == null) return true;
    try {
      final partes = t.split('.');
      final payload = utf8.decode(base64Url.decode(base64Url.normalize(partes[1])));
      final exp = (jsonDecode(payload)['exp'] as num).toInt();
      return DateTime.now().millisecondsSinceEpoch ~/ 1000 >= exp;
    } catch (_) {
      return true;
    }
  }

  Future<void> carregar() async {
    final p = await SharedPreferences.getInstance();
    token = p.getString('token');
    login = p.getString('login');
    if (!autenticado) {
      token = null;
      login = null;
    }
    reservas = _lerReservas(p);
    onboardingVisto = p.getBool('onboarding_visto') ?? false;
    carregada = true;
    notifyListeners();
  }

  Future<void> marcarOnboardingVisto() async {
    final p = await SharedPreferences.getInstance();
    await p.setBool('onboarding_visto', true);
    onboardingVisto = true;
    notifyListeners();
  }

  /// Volta a mostrar a introdução (útil para rever ou testar).
  void reverOnboarding() {
    onboardingVisto = false;
    notifyListeners();
  }

  Future<void> entrar(String novoToken, String novoLogin) async {
    final p = await SharedPreferences.getInstance();
    token = novoToken;
    login = novoLogin;
    await p.setString('token', novoToken);
    await p.setString('login', novoLogin);
    reservas = _lerReservas(p);
    notifyListeners();
  }

  Future<void> adicionarReserva(int id) async {
    if (reservas.contains(id)) return;
    reservas = [...reservas, id];
    final p = await SharedPreferences.getInstance();
    await p.setStringList('reservas_${login ?? ''}', reservas.map((e) => '$e').toList());
    notifyListeners();
  }

  Future<void> sair() async {
    final p = await SharedPreferences.getInstance();
    await p.remove('token');
    await p.remove('login');
    token = null;
    login = null;
    reservas = [];
    notifyListeners();
  }

  List<int> _lerReservas(SharedPreferences p) =>
      (p.getStringList('reservas_${login ?? ''}') ?? []).map(int.tryParse).whereType<int>().toList();
}

final sessao = Sessao();
