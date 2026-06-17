import '../models/leitura.dart';
import '../database/database_helper.dart';

// Repositório que centraliza as operações de leitura e escrita da tabela 'leituras' no SQLite
class LeituraRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  // Insere um novo registro de leitura no banco de dados local
  Future<int> insert(Leitura leitura) async {
    final db = await _dbHelper.database;
    return await db.insert('leituras', leitura.toMap());
  }

  // Busca e retorna todas as leituras de um usuário específico, ordenando pelas mais recentes
  Future<List<Leitura>> getLeiturasByUsuario(int usuarioId) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'leituras',
      where: 'usuarioId = ?',
      whereArgs: [usuarioId],
      orderBy: 'id DESC', // Mais recentes primeiro
    );
    return List.generate(maps.length, (i) {
      return Leitura.fromMap(maps[i]);
    });
  }

  // Atualiza um registro de leitura já existente no banco de dados local
  Future<int> update(Leitura leitura) async {
    final db = await _dbHelper.database;
    return await db.update(
      'leituras',
      leitura.toMap(),
      where: 'id = ?',
      whereArgs: [leitura.id],
    );
  }

  // Remove permanentemente uma leitura do banco de dados a partir do seu identificador
  Future<int> delete(int id) async {
    final db = await _dbHelper.database;
    return await db.delete(
      'leituras',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
