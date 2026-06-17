import '../models/usuario.dart';
import '../database/database_helper.dart';

// Repositório que gerencia as operações de persistência e consultas na tabela 'usuarios'
class UsuarioRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  // Insere um novo usuário no banco de dados local
  Future<int> insert(Usuario usuario) async {
    final db = await _dbHelper.database;
    return await db.insert('usuarios', usuario.toMap());
  }

  // Consulta o usuário filtrando por credenciais de acesso (email/nome e senha)
  Future<Usuario?> getUsuarioByLoginAndSenha(String login, String senha) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'usuarios',
      where: '(email = ? OR nome = ?) AND senha = ?',
      whereArgs: [login, login, senha],
    );

    if (maps.isNotEmpty) {
      return Usuario.fromMap(maps.first);
    }
    return null;
  }

  // Busca as informações completas do usuário pelo seu ID único
  Future<Usuario?> getUsuarioById(int id) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'usuarios',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isNotEmpty) {
      return Usuario.fromMap(maps.first);
    }
    return null;
  }

  // Atualiza os dados cadastrais e configurações do usuário no banco local
  Future<int> updateUsuario(Usuario usuario) async {
    final db = await _dbHelper.database;
    return await db.update(
      'usuarios',
      usuario.toMap(),
      where: 'id = ?',
      whereArgs: [usuario.id],
    );
  }
}
