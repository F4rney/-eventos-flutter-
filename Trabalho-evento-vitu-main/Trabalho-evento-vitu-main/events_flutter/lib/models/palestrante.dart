class Palestrante {
  final int? id;
  final String nome;
  final String curriculo;
  final String areaAtuacao;

  Palestrante({this.id, required this.nome, required this.curriculo, required this.areaAtuacao});

  factory Palestrante.fromJson(Map<String, dynamic> json) => Palestrante(
        id: json['id'] is int ? json['id'] as int : (json['id'] != null ? int.parse(json['id'].toString()) : null),
        nome: json['nome'] as String? ?? '',
        curriculo: json['curriculo'] as String? ?? '',
        areaAtuacao: json['areaAtuacao'] as String? ?? '',
      );

  Map<String, dynamic> toJson() => {
        if (id != null) 'id': id,
        'nome': nome,
        'curriculo': curriculo,
        'areaAtuacao': areaAtuacao,
      };

  @override
  String toString() => nome;
}
