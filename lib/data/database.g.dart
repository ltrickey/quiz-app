// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// **************************************************************************
// FloorGenerator
// **************************************************************************

abstract class $AppDatabaseBuilderContract {
  /// Adds migrations to the builder.
  $AppDatabaseBuilderContract addMigrations(List<Migration> migrations);

  /// Adds a database [Callback] to the builder.
  $AppDatabaseBuilderContract addCallback(Callback callback);

  /// Creates the database and initializes it.
  Future<AppDatabase> build();
}

// ignore: avoid_classes_with_only_static_members
class $FloorAppDatabase {
  /// Creates a database builder for a persistent database.
  /// Once a database is built, you should keep a reference to it and re-use it.
  static $AppDatabaseBuilderContract databaseBuilder(String name) =>
      _$AppDatabaseBuilder(name);

  /// Creates a database builder for an in memory database.
  /// Information stored in an in memory database disappears when the process is killed.
  /// Once a database is built, you should keep a reference to it and re-use it.
  static $AppDatabaseBuilderContract inMemoryDatabaseBuilder() =>
      _$AppDatabaseBuilder(null);
}

class _$AppDatabaseBuilder implements $AppDatabaseBuilderContract {
  _$AppDatabaseBuilder(this.name);

  final String? name;

  final List<Migration> _migrations = [];

  Callback? _callback;

  @override
  $AppDatabaseBuilderContract addMigrations(List<Migration> migrations) {
    _migrations.addAll(migrations);
    return this;
  }

  @override
  $AppDatabaseBuilderContract addCallback(Callback callback) {
    _callback = callback;
    return this;
  }

  @override
  Future<AppDatabase> build() async {
    final path = name != null
        ? await sqfliteDatabaseFactory.getDatabasePath(name!)
        : ':memory:';
    final database = _$AppDatabase();
    database.database = await database.open(
      path,
      _migrations,
      _callback,
    );
    return database;
  }
}

class _$AppDatabase extends AppDatabase {
  _$AppDatabase([StreamController<String>? listener]) {
    changeListener = listener ?? StreamController<String>.broadcast();
  }

  QuestionDao? _questionDaoInstance;

  QuizDao? _quizDaoInstance;

  Future<sqflite.Database> open(
    String path,
    List<Migration> migrations, [
    Callback? callback,
  ]) async {
    final databaseOptions = sqflite.OpenDatabaseOptions(
      version: 1,
      onConfigure: (database) async {
        await database.execute('PRAGMA foreign_keys = ON');
        await callback?.onConfigure?.call(database);
      },
      onOpen: (database) async {
        await callback?.onOpen?.call(database);
      },
      onUpgrade: (database, startVersion, endVersion) async {
        await MigrationAdapter.runMigrations(
            database, startVersion, endVersion, migrations);

        await callback?.onUpgrade?.call(database, startVersion, endVersion);
      },
      onCreate: (database, version) async {
        await database.execute(
            'CREATE TABLE IF NOT EXISTS `questions` (`id` INTEGER PRIMARY KEY AUTOINCREMENT, `quizId` INTEGER NOT NULL, `prompt` TEXT NOT NULL, `rightAnswer` TEXT NOT NULL, `wrongAnswers` TEXT NOT NULL)');
        await database.execute(
            'CREATE TABLE IF NOT EXISTS `quizzes` (`id` INTEGER PRIMARY KEY AUTOINCREMENT, `title` TEXT NOT NULL, `description` TEXT NOT NULL, `quizTime` INTEGER)');

        await callback?.onCreate?.call(database, version);
      },
    );
    return sqfliteDatabaseFactory.openDatabase(path, options: databaseOptions);
  }

  @override
  QuestionDao get questionDao {
    return _questionDaoInstance ??= _$QuestionDao(database, changeListener);
  }

  @override
  QuizDao get quizDao {
    return _quizDaoInstance ??= _$QuizDao(database, changeListener);
  }
}

class _$QuestionDao extends QuestionDao {
  _$QuestionDao(
    this.database,
    this.changeListener,
  )   : _queryAdapter = QueryAdapter(database),
        _questionEntityInsertionAdapter = InsertionAdapter(
            database,
            'questions',
            (QuestionEntity item) => <String, Object?>{
                  'id': item.id,
                  'quizId': item.quizId,
                  'prompt': item.prompt,
                  'rightAnswer': item.rightAnswer,
                  'wrongAnswers': item.wrongAnswers
                });

  final sqflite.DatabaseExecutor database;

  final StreamController<String> changeListener;

  final QueryAdapter _queryAdapter;

  final InsertionAdapter<QuestionEntity> _questionEntityInsertionAdapter;

  @override
  Future<List<QuestionEntity>> getQuestionsForQuiz(int quizId) async {
    return _queryAdapter.queryList('SELECT * FROM questions WHERE quizId = ?1',
        mapper: (Map<String, Object?> row) => QuestionEntity(
            id: row['id'] as int?,
            quizId: row['quizId'] as int,
            prompt: row['prompt'] as String,
            rightAnswer: row['rightAnswer'] as String,
            wrongAnswers: row['wrongAnswers'] as String),
        arguments: [quizId]);
  }

  @override
  Future<QuestionEntity?> getQuestionById(int id) async {
    return _queryAdapter.query('SELECT * FROM questions WHERE id = ?1',
        mapper: (Map<String, Object?> row) => QuestionEntity(
            id: row['id'] as int?,
            quizId: row['quizId'] as int,
            prompt: row['prompt'] as String,
            rightAnswer: row['rightAnswer'] as String,
            wrongAnswers: row['wrongAnswers'] as String),
        arguments: [id]);
  }

  @override
  Future<int> insertQuestion(QuestionEntity question) {
    return _questionEntityInsertionAdapter.insertAndReturnId(
        question, OnConflictStrategy.abort);
  }
}

class _$QuizDao extends QuizDao {
  _$QuizDao(
    this.database,
    this.changeListener,
  )   : _queryAdapter = QueryAdapter(database),
        _quizEntityInsertionAdapter = InsertionAdapter(
            database,
            'quizzes',
            (QuizEntity item) => <String, Object?>{
                  'id': item.id,
                  'title': item.title,
                  'description': item.description,
                  'quizTime': item.quizTime
                });

  final sqflite.DatabaseExecutor database;

  final StreamController<String> changeListener;

  final QueryAdapter _queryAdapter;

  final InsertionAdapter<QuizEntity> _quizEntityInsertionAdapter;

  @override
  Future<List<QuizEntity>> getAllQuizzes() async {
    return _queryAdapter.queryList('SELECT * FROM quizzes',
        mapper: (Map<String, Object?> row) => QuizEntity(
            id: row['id'] as int?,
            title: row['title'] as String,
            description: row['description'] as String,
            quizTime: row['quizTime'] as int?));
  }

  @override
  Future<QuizEntity?> getQuizById(int id) async {
    return _queryAdapter.query('SELECT * FROM quizzes WHERE id = ?1',
        mapper: (Map<String, Object?> row) => QuizEntity(
            id: row['id'] as int?,
            title: row['title'] as String,
            description: row['description'] as String,
            quizTime: row['quizTime'] as int?),
        arguments: [id]);
  }

  @override
  Future<int> insertQuiz(QuizEntity quiz) {
    return _quizEntityInsertionAdapter.insertAndReturnId(
        quiz, OnConflictStrategy.abort);
  }
}
