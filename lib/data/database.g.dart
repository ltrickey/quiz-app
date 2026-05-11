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

  QuizAttemptDao? _quizAttemptDaoInstance;

  QuestionAttemptDao? _questionAttemptDaoInstance;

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
            'CREATE TABLE IF NOT EXISTS `quizzes` (`id` INTEGER PRIMARY KEY AUTOINCREMENT, `title` TEXT NOT NULL, `description` TEXT NOT NULL, `quizTime` INTEGER, `createdAt` INTEGER NOT NULL)');
        await database.execute(
            'CREATE TABLE IF NOT EXISTS `questionAttempts` (`id` INTEGER PRIMARY KEY AUTOINCREMENT, `quizAttemptId` INTEGER NOT NULL, `prompt` TEXT NOT NULL, `correct` INTEGER NOT NULL)');
        await database.execute(
            'CREATE TABLE IF NOT EXISTS `quizAttempts` (`id` INTEGER PRIMARY KEY AUTOINCREMENT, `quizId` INTEGER NOT NULL, `finishTime` INTEGER NOT NULL, `secondsToFinish` INTEGER NOT NULL, `numCorrect` INTEGER NOT NULL, `numTotal` INTEGER NOT NULL)');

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

  @override
  QuizAttemptDao get quizAttemptDao {
    return _quizAttemptDaoInstance ??=
        _$QuizAttemptDao(database, changeListener);
  }

  @override
  QuestionAttemptDao get questionAttemptDao {
    return _questionAttemptDaoInstance ??=
        _$QuestionAttemptDao(database, changeListener);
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
                  'quizTime': item.quizTime,
                  'createdAt': _dateTimeConverter.encode(item.createdAt)
                });

  final sqflite.DatabaseExecutor database;

  final StreamController<String> changeListener;

  final QueryAdapter _queryAdapter;

  final InsertionAdapter<QuizEntity> _quizEntityInsertionAdapter;

  @override
  Future<List<QuizEntity>> getAllQuizzes() async {
    return _queryAdapter.queryList(
        'SELECT * FROM quizzes ORDER BY createdAt DESC',
        mapper: (Map<String, Object?> row) => QuizEntity(
            id: row['id'] as int?,
            title: row['title'] as String,
            description: row['description'] as String,
            quizTime: row['quizTime'] as int?,
            createdAt: _dateTimeConverter.decode(row['createdAt'] as int)));
  }

  @override
  Future<QuizEntity?> getQuizById(int id) async {
    return _queryAdapter.query('SELECT * FROM quizzes WHERE id = ?1',
        mapper: (Map<String, Object?> row) => QuizEntity(
            id: row['id'] as int?,
            title: row['title'] as String,
            description: row['description'] as String,
            quizTime: row['quizTime'] as int?,
            createdAt: _dateTimeConverter.decode(row['createdAt'] as int)),
        arguments: [id]);
  }

  @override
  Future<int> insertQuiz(QuizEntity quiz) {
    return _quizEntityInsertionAdapter.insertAndReturnId(
        quiz, OnConflictStrategy.abort);
  }
}

class _$QuizAttemptDao extends QuizAttemptDao {
  _$QuizAttemptDao(
    this.database,
    this.changeListener,
  )   : _queryAdapter = QueryAdapter(database),
        _quizAttemptEntityInsertionAdapter = InsertionAdapter(
            database,
            'quizAttempts',
            (QuizAttemptEntity item) => <String, Object?>{
                  'id': item.id,
                  'quizId': item.quizId,
                  'finishTime': _dateTimeConverter.encode(item.finishTime),
                  'secondsToFinish': item.secondsToFinish,
                  'numCorrect': item.numCorrect,
                  'numTotal': item.numTotal
                });

  final sqflite.DatabaseExecutor database;

  final StreamController<String> changeListener;

  final QueryAdapter _queryAdapter;

  final InsertionAdapter<QuizAttemptEntity> _quizAttemptEntityInsertionAdapter;

  @override
  Future<List<QuizAttemptEntity>> getAttemptsForQuiz(int quizId) async {
    return _queryAdapter.queryList(
        'SELECT * FROM quizAttempts WHERE quizId = ?1 ORDER BY finishTime DESC',
        mapper: (Map<String, Object?> row) => QuizAttemptEntity(
            id: row['id'] as int?,
            quizId: row['quizId'] as int,
            finishTime: _dateTimeConverter.decode(row['finishTime'] as int),
            secondsToFinish: row['secondsToFinish'] as int,
            numCorrect: row['numCorrect'] as int,
            numTotal: row['numTotal'] as int),
        arguments: [quizId]);
  }

  @override
  Future<int> insertQuizAttempt(QuizAttemptEntity questionAttempt) {
    return _quizAttemptEntityInsertionAdapter.insertAndReturnId(
        questionAttempt, OnConflictStrategy.abort);
  }
}

class _$QuestionAttemptDao extends QuestionAttemptDao {
  _$QuestionAttemptDao(
    this.database,
    this.changeListener,
  )   : _queryAdapter = QueryAdapter(database),
        _questionAttemptEntityInsertionAdapter = InsertionAdapter(
            database,
            'questionAttempts',
            (QuestionAttemptEntity item) => <String, Object?>{
                  'id': item.id,
                  'quizAttemptId': item.quizAttemptId,
                  'prompt': item.prompt,
                  'correct': item.correct ? 1 : 0
                });

  final sqflite.DatabaseExecutor database;

  final StreamController<String> changeListener;

  final QueryAdapter _queryAdapter;

  final InsertionAdapter<QuestionAttemptEntity>
      _questionAttemptEntityInsertionAdapter;

  @override
  Future<List<QuestionAttemptEntity>> getQuestionsForAttempt(
      int quizAttemptId) async {
    return _queryAdapter.queryList(
        'SELECT * FROM questionAttempts WHERE quizAttemptId = ?1',
        mapper: (Map<String, Object?> row) => QuestionAttemptEntity(
            id: row['id'] as int?,
            quizAttemptId: row['quizAttemptId'] as int,
            prompt: row['prompt'] as String,
            correct: (row['correct'] as int) != 0),
        arguments: [quizAttemptId]);
  }

  @override
  Future<int> insertQuestionAttempt(QuestionAttemptEntity questionAttempt) {
    return _questionAttemptEntityInsertionAdapter.insertAndReturnId(
        questionAttempt, OnConflictStrategy.abort);
  }
}

// ignore_for_file: unused_element
final _dateTimeConverter = DateTimeConverter();
