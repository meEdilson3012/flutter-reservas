import 'package:flutter/material.dart';

/// Configuração do app. Os valores podem ser trocados ao correr, sem mexer no código:
///   flutter run -d chrome --web-port 3000 --dart-define=API_URL=http://localhost:8080
///   (emulador Android: --dart-define=API_URL=http://10.0.2.2:8080)
class Config {
  static const apiUrl = String.fromEnvironment('API_URL', defaultValue: 'https://api-reservas-1-zjal.onrender.com');
  static const nomeBarbearia = String.fromEnvironment('NOME_BARBEARIA', defaultValue: 'Barbearia');
  static const endereco = String.fromEnvironment('ENDERECO', defaultValue: 'Endereço da barbearia');
  static const moeda = String.fromEnvironment('MOEDA', defaultValue: 'XOF');
  static const imagemCapa =
      'https://images.unsplash.com/photo-1503951914875-452162b0f3f1?auto=format&fit=crop&w=900&q=80';
  static const intervaloAtualizacao = Duration(seconds: 20);
}

class Cores {
  static const verde = Color(0xFF39ED22);
  static const verdeEscuro = Color(0xFF0B3B06);
  static const superficie = Color(0xFF1C1C20);
  static const borda = Color(0xFF2B2B31);
  static const textoSuave = Color(0xFF9E9EA8);
  static const vermelho = Color(0xFFE54D42);
  static const ocre = Color(0xFFE0A526);
  static const azul = Color(0xFF7FA6E8);
}
