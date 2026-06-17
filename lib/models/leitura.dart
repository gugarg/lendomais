// Representa o modelo de dados de um livro registrado para leitura
class Leitura {
  final int? id;
  final int usuarioId;
  final String tituloLivro;
  final String autor;
  final String genero;
  final int paginasTotais;
  final int paginasLidas;
  final String statusLeitura; // Lendo, Concluído, Pausado
  final DateTime? dataInicio;
  final DateTime? dataConclusao;
  final String? observacoes;
  final String? capaPath; // Caminho local da capa do livro (#12)

  Leitura({
    this.id,
    required this.usuarioId,
    required this.tituloLivro,
    required this.autor,
    required this.genero,
    required this.paginasTotais,
    required this.paginasLidas,
    required this.statusLeitura,
    this.dataInicio,
    this.dataConclusao,
    this.observacoes,
    this.capaPath,
  });

  // Calcula o percentual de conclusão da leitura atual de forma segura
  double get percentualConcluido {
    if (paginasTotais == 0) return 0.0;
    return (paginasLidas / paginasTotais).clamp(0.0, 1.0);
  }

  // Gera uma nova instância copiando os dados existentes e sobrepondo apenas os informados
  Leitura copyWith({
    int? id,
    int? usuarioId,
    String? tituloLivro,
    String? autor,
    String? genero,
    int? paginasTotais,
    int? paginasLidas,
    String? statusLeitura,
    DateTime? dataInicio,
    DateTime? dataConclusao,
    String? observacoes,
    String? capaPath,
  }) {
    return Leitura(
      id: id ?? this.id,
      usuarioId: usuarioId ?? this.usuarioId,
      tituloLivro: tituloLivro ?? this.tituloLivro,
      autor: autor ?? this.autor,
      genero: genero ?? this.genero,
      paginasTotais: paginasTotais ?? this.paginasTotais,
      paginasLidas: paginasLidas ?? this.paginasLidas,
      statusLeitura: statusLeitura ?? this.statusLeitura,
      dataInicio: dataInicio ?? this.dataInicio,
      dataConclusao: dataConclusao ?? this.dataConclusao,
      observacoes: observacoes ?? this.observacoes,
      capaPath: capaPath ?? this.capaPath,
    );
  }

  // Converte a instância da classe em um Map chave-valor compatível com o banco SQLite
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'usuarioId': usuarioId,
      'tituloLivro': tituloLivro,
      'autor': autor,
      'genero': genero,
      'paginasTotais': paginasTotais,
      'paginasLidas': paginasLidas,
      'statusLeitura': statusLeitura,
      'dataInicio': dataInicio?.toIso8601String(),
      'dataConclusao': dataConclusao?.toIso8601String(),
      'observacoes': observacoes,
      'capaPath': capaPath,
    };
  }

  // Cria um objeto Leitura a partir de um mapa de dados vindo do banco de dados
  factory Leitura.fromMap(Map<String, dynamic> map) {
    return Leitura(
      id: map['id'],
      usuarioId: map['usuarioId'],
      tituloLivro: map['tituloLivro'],
      autor: map['autor'],
      genero: map['genero'],
      paginasTotais: map['paginasTotais'],
      paginasLidas: map['paginasLidas'],
      statusLeitura: map['statusLeitura'],
      dataInicio: map['dataInicio'] != null ? DateTime.parse(map['dataInicio']) : null,
      dataConclusao: map['dataConclusao'] != null ? DateTime.parse(map['dataConclusao']) : null,
      observacoes: map['observacoes'],
      capaPath: map['capaPath'],
    );
  }
}
