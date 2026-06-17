// Representa a meta anual de leitura de livros estabelecida pelo usuário
class MetaLeitura {
  final int? id;
  final int usuarioId;
  final int ano;
  final int metaLivros;
  final DateTime criadoEm;

  MetaLeitura({
    this.id,
    required this.usuarioId,
    required this.ano,
    required this.metaLivros,
    required this.criadoEm,
  });

  // Converte o objeto de meta de leitura em formato de Map para persistência local
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'usuarioId': usuarioId,
      'ano': ano,
      'metaLivros': metaLivros,
      'criadoEm': criadoEm.toIso8601String(),
    };
  }

  // Constrói uma instância da meta com base nas colunas do banco de dados SQLite
  factory MetaLeitura.fromMap(Map<String, dynamic> map) {
    return MetaLeitura(
      id: map['id'],
      usuarioId: map['usuarioId'],
      ano: map['ano'],
      metaLivros: map['metaLivros'],
      criadoEm: DateTime.parse(map['criadoEm']),
    );
  }

  // Retorna uma nova instância com a quantidade de livros atualizada mantendo os outros dados
  MetaLeitura copyWith({int? metaLivros}) {
    return MetaLeitura(
      id: id,
      usuarioId: usuarioId,
      ano: ano,
      metaLivros: metaLivros ?? this.metaLivros,
      criadoEm: criadoEm,
    );
  }
}
