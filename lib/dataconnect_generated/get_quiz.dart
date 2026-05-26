part of 'generated.dart';

class GetQuizVariablesBuilder {
  String id;

  final FirebaseDataConnect _dataConnect;
  GetQuizVariablesBuilder(this._dataConnect, {required  this.id,});
  Deserializer<GetQuizData> dataDeserializer = (dynamic json)  => GetQuizData.fromJson(jsonDecode(json));
  Serializer<GetQuizVariables> varsSerializer = (GetQuizVariables vars) => jsonEncode(vars.toJson());
  Future<QueryResult<GetQuizData, GetQuizVariables>> execute({QueryFetchPolicy fetchPolicy = QueryFetchPolicy.preferCache}) {
    return ref().execute(fetchPolicy: fetchPolicy);
  }

  QueryRef<GetQuizData, GetQuizVariables> ref() {
    GetQuizVariables vars= GetQuizVariables(id: id,);
    return _dataConnect.query("GetQuiz", dataDeserializer, varsSerializer, vars);
  }
}

@immutable
class GetQuizQuiz {
  final String id;
  final String title;
  final String description;
  final int? quizTime;
  final Timestamp createdAt;
  final String createdByUsername;
  final List<GetQuizQuizQuestions> questions;
  GetQuizQuiz.fromJson(dynamic json):
  
  id = nativeFromJson<String>(json['id']),
  title = nativeFromJson<String>(json['title']),
  description = nativeFromJson<String>(json['description']),
  quizTime = json['quizTime'] == null ? null : nativeFromJson<int>(json['quizTime']),
  createdAt = Timestamp.fromJson(json['createdAt']),
  createdByUsername = nativeFromJson<String>(json['createdByUsername']),
  questions = (json['questions'] as List<dynamic>)
        .map((e) => GetQuizQuizQuestions.fromJson(e))
        .toList();
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final GetQuizQuiz otherTyped = other as GetQuizQuiz;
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

  GetQuizQuiz({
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
class GetQuizQuizQuestions {
  final String id;
  final String prompt;
  final String rightAnswer;
  final List<String> wrongAnswers;
  GetQuizQuizQuestions.fromJson(dynamic json):
  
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

    final GetQuizQuizQuestions otherTyped = other as GetQuizQuizQuestions;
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

  GetQuizQuizQuestions({
    required this.id,
    required this.prompt,
    required this.rightAnswer,
    required this.wrongAnswers,
  });
}

@immutable
class GetQuizData {
  final GetQuizQuiz? quiz;
  GetQuizData.fromJson(dynamic json):
  
  quiz = json['quiz'] == null ? null : GetQuizQuiz.fromJson(json['quiz']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final GetQuizData otherTyped = other as GetQuizData;
    return quiz == otherTyped.quiz;
    
  }
  @override
  int get hashCode => quiz.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    if (quiz != null) {
      json['quiz'] = quiz!.toJson();
    }
    return json;
  }

  GetQuizData({
    this.quiz,
  });
}

@immutable
class GetQuizVariables {
  final String id;
  @Deprecated('fromJson is deprecated for Variable classes as they are no longer required for deserialization.')
  GetQuizVariables.fromJson(Map<String, dynamic> json):
  
  id = nativeFromJson<String>(json['id']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final GetQuizVariables otherTyped = other as GetQuizVariables;
    return id == otherTyped.id;
    
  }
  @override
  int get hashCode => id.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['id'] = nativeToJson<String>(id);
    return json;
  }

  GetQuizVariables({
    required this.id,
  });
}

