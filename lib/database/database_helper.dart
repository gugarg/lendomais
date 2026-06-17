import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:flutter/foundation.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

// Classe utilitária que gerencia a conexão e inicialização do banco de dados SQLite
class DatabaseHelper {
  // Mantém uma única instância da classe para implementar o padrão Singleton
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;

  // Retorna a conexão ativa do banco de dados, inicializando-a caso ainda não exista
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  // Inicializa o banco de dados local definindo o arquivo e configurando o suporte multiplataforma (desktop)
  Future<Database> _initDatabase() async {
    // Inicializa a factory do SQLite para Windows, Mac e Linux
    if (!kIsWeb && (defaultTargetPlatform == TargetPlatform.windows || 
                    defaultTargetPlatform == TargetPlatform.linux || 
                    defaultTargetPlatform == TargetPlatform.macOS)) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }

    String path = join(await getDatabasesPath(), 'leitura_app.db');
    return await openDatabase(
      path,
      version: 2,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  // Cria a estrutura de tabelas iniciais necessárias para o funcionamento do aplicativo
  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE usuarios(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nome TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        senha TEXT NOT NULL,
        dataCadastro TEXT NOT NULL,
        avatarEmoji TEXT DEFAULT '📚'
      )
    ''');

    await db.execute('''
      CREATE TABLE leituras(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        usuarioId INTEGER NOT NULL,
        tituloLivro TEXT NOT NULL,
        autor TEXT NOT NULL,
        genero TEXT NOT NULL,
        paginasTotais INTEGER NOT NULL,
        paginasLidas INTEGER NOT NULL,
        statusLeitura TEXT NOT NULL,
        dataInicio TEXT,
        dataConclusao TEXT,
        observacoes TEXT,
        capaPath TEXT,
        FOREIGN KEY (usuarioId) REFERENCES usuarios (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE metas_leitura(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        usuarioId INTEGER NOT NULL,
        ano INTEGER NOT NULL,
        metaLivros INTEGER NOT NULL,
        criadoEm TEXT NOT NULL,
        UNIQUE(usuarioId, ano),
        FOREIGN KEY (usuarioId) REFERENCES usuarios (id) ON DELETE CASCADE
      )
    ''');
  }

  // Realiza as migrações estruturais necessárias quando a versão do banco de dados é atualizada
  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('ALTER TABLE leituras ADD COLUMN capaPath TEXT');
      await db.execute("ALTER TABLE usuarios ADD COLUMN avatarEmoji TEXT DEFAULT '📚'");
      await db.execute('''
        CREATE TABLE IF NOT EXISTS metas_leitura(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          usuarioId INTEGER NOT NULL,
          ano INTEGER NOT NULL,
          metaLivros INTEGER NOT NULL,
          criadoEm TEXT NOT NULL,
          UNIQUE(usuarioId, ano),
          FOREIGN KEY (usuarioId) REFERENCES usuarios (id) ON DELETE CASCADE
        )
      ''');
    }
  }
}
