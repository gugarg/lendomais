// Representa o modelo de dados de um usuário cadastrado no aplicativo
class Usuario {
  final int? id;
  final String nome;
  final String email;
  final String senha;
  final DateTime dataCadastro;
  final String avatarEmoji; // Emoji personalizável (#15)

  Usuario({
    this.id,
    required this.nome,
    required this.email,
    required this.senha,
    required this.dataCadastro,
    this.avatarEmoji = '📚',
  });

  // Cria um clone do usuário atual com a possibilidade de modificar seus atributos pontualmente
  Usuario copyWith({
    int? id,
    String? nome,
    String? email,
    String? senha,
    DateTime? dataCadastro,
    String? avatarEmoji,
  }) {
    return Usuario(
      id: id ?? this.id,
      nome: nome ?? this.nome,
      email: email ?? this.email,
      senha: senha ?? this.senha,
      dataCadastro: dataCadastro ?? this.dataCadastro,
      avatarEmoji: avatarEmoji ?? this.avatarEmoji,
    );
  }

  // Mapeia os dados da classe para salvar no banco de dados SQLite
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nome': nome,
      'email': email,
      'senha': senha,
      'dataCadastro': dataCadastro.toIso8601String(),
      'avatarEmoji': avatarEmoji,
    };
  }

  // Gera uma entidade Usuario recuperando e mapeando as informações do banco de dados
  factory Usuario.fromMap(Map<String, dynamic> map) {
    return Usuario(
      id: map['id'],
      nome: map['nome'],
      email: map['email'],
      senha: map['senha'],
      dataCadastro: DateTime.parse(map['dataCadastro']),
      avatarEmoji: map['avatarEmoji'] ?? '📚',
    );
  }
}
