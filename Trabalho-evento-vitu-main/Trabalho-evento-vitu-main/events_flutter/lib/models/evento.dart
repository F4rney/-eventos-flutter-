class Evento {
  final int? id;
  final String nome;
  final String descricao;
  final String data; // ISO date string
  final String local;
  final int capacidade;

  Evento({this.id, required this.nome, required this.descricao, required this.data, required this.local, required this.capacidade});

  factory Evento.fromJson(Map<String, dynamic> json) => Evento(
        id: json['id'] is int ? json['id'] as int : (json['id'] != null ? int.parse(json['id'].toString()) : null),
        nome: json['nome'] as String? ?? '',
        descricao: json['descricao'] as String? ?? '',
        data: json['data'] as String? ?? '',
        local: json['local'] as String? ?? '',
        capacidade: json['capacidade'] is int ? json['capacidade'] as int : int.parse((json['capacidade'] ?? '0').toString()),
      );

  Map<String, dynamic> toJson() => {
        if (id != null) 'id': id,
        'nome': nome,
        'descricao': descricao,
        'data': data,
        'local': local,
        'capacidade': capacidade,
      };

  @override
  String toString() => nome;
}
