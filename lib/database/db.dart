import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

/// Classe utilitária baseada no padrão Singleton para gerenciar 
/// a conexão com o banco de dados local SQLite.
class DatabaseHelper {
  // Construtor privado para evitar que a classe seja instanciada múltiplas vezes.
  DatabaseHelper._internal();

  /// Instância única global para acesso ao banco de dados.
  static final DatabaseHelper instance = DatabaseHelper._internal();

  static Database? _database;

  /// Retorna a instância ativa do banco de dados. 
  /// Caso não exista, inicializa o banco de dados antes de retorná-lo.
  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  /// Inicializa e configura a conexão com o banco de dados SQLite.
  /// 
  /// Define o caminho do banco de dados na estrutura do sistema de arquivos
  /// e abre a conexão, criando o banco se não existir.
  Future<Database> _initDatabase() async {
    // Obtém o diretório padrão onde os bancos de dados são armazenados na plataforma atual.
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'nexoflow.db');

    return openDatabase(
      path,
      version: 1, // Versão inicial do schema do banco
      onCreate: _onCreate,
    );
  }

  /// Cria as tabelas iniciais necessárias para a aplicação.
  /// Este método é chamado apenas uma vez quando o banco de dados é criado pela primeira vez.
  Future<void> _onCreate(Database db, int version) async {
    // Tabela para armazenar os registros de despesas.
    await db.execute('''
      CREATE TABLE expenses (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        value REAL NOT NULL,
        category TEXT NOT NULL,
        date TEXT NOT NULL,
        description TEXT NOT NULL
      )
    ''');

    // Tabela para persistir categorias personalizadas adicionadas pelo usuário.
    await db.execute('''
      CREATE TABLE custom_categories (
        name TEXT PRIMARY KEY
      )
    ''');
  }
}