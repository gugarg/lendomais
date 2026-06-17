import '../models/meta_leitura.dart';
import '../database/database_helper.dart';

// Repositório encarregado pelas operações de persistência e consulta da tabela 'metas_leitura' no SQLite
class MetaRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  // Insere um novo registro de meta de leitura no banco de dados
  Future<int> insert(MetaLeitura meta) async {
    final db = await _dbHelper.database;
    return await db.insert('metas_leitura', meta.toMap());
  }

  // Busca uma meta de leitura específica filtrando por usuário e ano correspondente
  Future<MetaLeitura?> getMetaByUsuarioAndAno(int usuarioId, int ano) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'metas_leitura',
      where: 'usuarioId = ? AND ano = ?',
      whereArgs: [usuarioId, ano],
    );
    if (maps.isNotEmpty) {
      return MetaLeitura.fromMap(maps.first);
    }
    return null;
  }

  // Atualiza os dados de uma meta de leitura pré-existente
  Future<int> update(MetaLeitura meta) async {
    final db = await _dbHelper.database;
    return await db.update(
      'metas_leitura',
      meta.toMap(),
      where: 'id = ?',
      whereArgs: [meta.id],
    );
  }

  // Cria uma nova meta ou atualiza o registro atual se a meta para aquele ano já existir
  Future<void> upsert(MetaLeitura meta) async {
    final existente = await getMetaByUsuarioAndAno(meta.usuarioId, meta.ano);
    if (existente != null) {
      await update(meta.copyWith(metaLivros: meta.metaLivros));
    } else {
      await insert(meta);
    }
  }
}
