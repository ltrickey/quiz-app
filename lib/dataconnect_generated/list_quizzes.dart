part of 'generated.dart';

class ListQuizzesVariablesBuilder {
  
  final FirebaseDataConnect _dataConnect;
  ListQuizzesVariablesBuilder(this._dataConnect, );
  Deserializer<ListQuizzesData> dataDeserializer = (dynamic json)  => ListQuizzesData.fromJson(jsonDecode(json));
  
  Future<QueryResult<ListQuizzesData, void>> execute({QueryFetchPolicy fetchPolicy = QueryFetchPolicy.preferCache}) {
    return ref().execute(fetchPolicy: fetchPolicy);
  }

  QueryRef<ListQuizzesData, void> ref() {
    
    return _dataConnect.query("ListQuizzes", dataDeserializer, emptySerializer, null);
  }
}

@immutable
class ListQuizzesQuizzes {
  final String id;
  final String title;
  final String description;
  final int? quizTime;
  final Timestamp createdAt;
  final String createdByUsername;
  final List<ListQuizzesQuizzesQuestions> questions;
  ListQuizzesQuizzes.fromJson(dynamic json):
  
  id = nativeFromJson<String>(json['id']),
  title = nativeFromJson<String>(json['title']),
  description = nativeFromJson<String>(json['description']),
  quizTime = json['quizTime'] == null ? null : nativeFromJson<int>(json['quizTime']),
  createdAt = Timestamp.fromJson(json['createdAt']),
  createdByUsername = nativeFromJson<String>(json['createdByUsername']),
  questions = (json['questions'] as List<dynamic>)
        .map((e) => ListQuizzesQuizzesQuestions.fromJson(e))
        .toList();
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final ListQuizzesQuizzes otherTyped = other as ListQuizzesQuizzes;
    return id == otherTyped.id && 
    title == otherTyped.title && 
    description == otherTyped.description && 
    quizTime == otherTyped.quizTime && 
    createdAt == otherTyped.createdAt && 
    createdByUsername == otherTyped.createdByUsername && 
    questions == otherTyped.questions;
    
  }
  @override
  int get hashCode => Object.hashAll([id.hashCode, title.hashCode, description.hashCode, quizTime.hashCode, createdAt.hashCode, createdByUsername.hashCode, questions.hashCode]);
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['id'] = nativeToJson<String>(id);
    json['title'] = nativeToJson<String>(title);
    json['description'] = nativeToJson<String>(description);
    if (quizTime != null) {
      json['quizTime'] = nativeToJson<int?>(quizTime);
    }
    json['createdAt'] = createdAt.toJson();
    json['createdByUsername'] = nativeToJson<String>(createdByUsername);
    json['questions'] = questions.map((e) => e.toJson()).toList();
    return json;
  }

  ListQuizzesQuizzes({
    required this.id,
    required this.title,
    required this.description,
    this.quizTime,
    required this.createdAt,
    required this.createdByUsername,
    required this.questions,
  });
}

@immutable
class ListQuizzesQuizzesQuestions {
  final String id;
  final String prompt;
  final String rightAnswer;
  final List<String> wrongAnswers;
  ListQuizzesQuizzesQuestions.fromJson(dynamic json):
  
  id = nativeFromJson<String>(json['id']),
  prompt = nativeFromJson<String>(json['prompt']),
  rightAnswer = nativeFromJson<String>(json['rightAnswer']),
  wrongAnswers = (json['wrongAnswers'] as List<dynamic>)
        .map((e) => nativeFromJson<String>(e))
        .toList();
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final ListQuizzesQuizzesQuestions otherTyped = other as ListQuizzesQuizzesQuestions;
    return id == otherTyped.id && 
    prompt == otherTyped.prompt && 
    rightAnswer == otherTyped.rightAnswer && 
    wrongAnswers == otherTyped.wrongAnswers;
    
  }
  @override
  int get hashCode => Object.hashAll([id.hashCode, prompt.hashCode, rightAnswer.hashCode, wrongAnswers.hashCode]);
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['id'] = nativeToJson<String>(id);
    json['prompt'] = nativeToJson<String>(prompt);
    json['rightAnswer'] = nativeToJson<String>(rightAnswer);
    json['wrongAnswers'] = wrongAnswers.map((e) => nativeToJson<String>(e)).toList();
    return json;
  }

  ListQuizzesQuizzesQuestions({
    required this.id,
    required this.prompt,
    required this.rightAnswer,
    required this.wrongAnswers,
  });
}

@immutable
class ListQuizzesData {
  final List<ListQuizzesQuizzes> quizzes;
  ListQuizzesData.fromJson(dynamic json):
  
  quizzes = (json['quizzes'] as List<dynamic>)
        .map((e) => ListQuizzesQuizzes.fromJson(e))
        .toList();
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final ListQuizzesData otherTyped = other as ListQuizzesData;
    return quizzes == otherTyped.quizzes;
    
  }
  @override
  int get hashCode => quizzes.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['quizzes'] = quizzes.map((e) => e.toJson()).toList();
    return json;
  }

  ListQuizzesData({
    required this.quizzes,
  });
}

