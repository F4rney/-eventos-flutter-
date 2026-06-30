class Participante {
  final int? id;
  final String nome;
  final String email;
  final String cpf;

  Participante({this.id, required this.nome, required this.email, required this.cpf});

  factory Participante.fromJson(Map<String, dynamic> json) => Participante(
        id: json['id'] is int ? json['id'] as int : (json['id'] != null ? int.parse(json['id'].toString()) : null),
        nome: json['nome'] as String? ?? '',
        email: json['email'] as String? ?? '',
        cpf: json['cpf'] as String? ?? '',
      );

  Map<String, dynamic> toJson() => {
        if (id != null) 'id': id,
        'nome': nome,
        'email': email,
        'cpf': cpf,
      };

  @override
  String toString() => nome;
}
