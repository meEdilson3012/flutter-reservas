import 'package:barber/Dados/config.dart';

class Servico {
  final int id;
  final String nome;
  final String descricao;
  final double preco;
  final int duracao; // minutos

  const Servico({
    required this.id,
    required this.nome,
    required this.descricao,
    required this.preco,
    required this.duracao,
  });

  factory Servico.fromJson(Map<String, dynamic> j) => Servico(
        id: (j['id'] as num?)?.toInt() ?? 0,
        nome: (j['nome'] ?? '') as String,
        descricao: (j['descricao'] ?? '') as String,
        preco: (j['preco'] as num?)?.toDouble() ?? 0,
        duracao: (j['duracao'] as num?)?.toInt() ?? 0,
      );

  String get precoTexto => formatarPreco(preco);
  String get duracaoTexto => duracao > 0 ? '$duracao min' : '';
}

/// Estados do backend: reservado, proximo, acontecendo, terminado, cancelado, remarcado.
class Reserva {
  final int id;
  final Servico servico;
  final String data; // yyyy-MM-dd
  final String estado;

  const Reserva({required this.id, required this.servico, required this.data, required this.estado});

  factory Reserva.fromJson(Map<String, dynamic> j) => Reserva(
        id: (j['id'] as num?)?.toInt() ?? 0,
        servico: Servico.fromJson((j['servicos'] as Map<String, dynamic>?) ?? <String, dynamic>{}),
        data: (j['dataReserva'] ?? '') as String,
        estado: (j['estado'] ?? '') as String,
      );

  DateTime get dia => DateTime.tryParse(data) ?? DateTime.now();
}

String formatarData(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

DateTime hojeSemHora() {
  final n = DateTime.now();
  return DateTime(n.year, n.month, n.day);
}

const _meses = [
  'janeiro', 'fevereiro', 'março', 'abril', 'maio', 'junho',
  'julho', 'agosto', 'setembro', 'outubro', 'novembro', 'dezembro'
];
const _dias = [
  'segunda-feira', 'terça-feira', 'quarta-feira', 'quinta-feira',
  'sexta-feira', 'sábado', 'domingo'
];

/// "Hoje", "Amanhã" ou "sábado, 12 de dezembro".
String descreverDia(DateTime d) {
  final hoje = hojeSemHora();
  final dia = DateTime(d.year, d.month, d.day);
  final diff = dia.difference(hoje).inDays;
  if (diff == 0) return 'Hoje';
  if (diff == 1) return 'Amanhã';
  return '${_dias[d.weekday - 1]}, ${d.day} de ${_meses[d.month - 1]}';
}

String formatarPreco(double v) =>
    v == v.roundToDouble() ? '${v.round()} ${Config.moeda}' : '${v.toStringAsFixed(2)} ${Config.moeda}';

const rotuloEstado = {
  'reservado': 'Reservado',
  'proximo': 'A seguir',
  'acontecendo': 'Em atendimento',
  'terminado': 'Concluído',
  'cancelado': 'Cancelado',
  'remarcado': 'Remarcado',
};
