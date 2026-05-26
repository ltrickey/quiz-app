part of 'generated.dart';

class GetAttemptsForQuizVariablesBuilder {
  String quizId;

  final FirebaseDataConnect _dataConnect;
  GetAttemptsForQuizVariablesBuilder(this._dataConnect, {required  this.quizId,});
  Deserializer<GetAttemptsForQuizData> dataDeserializer = (dynamic json)  => GetAttemptsForQuizData.fromJson(jsonDecode(json));
  Serializer<GetAttemptsForQuizVariables> varsSerializer = (GetAttemptsForQuizVariables vars) => jsonEncode(vars.toJson());
  Future<QueryResult<GetAttemptsForQuizData, GetAttemptsForQuizVariables>> execute({QueryFetchPolicy fetchPolicy = QueryFetchPolicy.preferCache}) {
    return ref().execute(fetchPolicy: fetchPolicy);
  }

  QueryRef<GetAttemptsForQuizData, GetAttemptsForQuizVariables> ref() {
    GetAttemptsForQuizVariables vars= GetAttemptsForQuizVariables(quizId: quizId,);
    return _dataConnect.query("GetAttemptsForQuiz", dataDeserializer, varsSerializer, vars);
  }
}

@immutable
class GetAttemptsForQuizQuizAttempts {
  final String id;
  final Timestamp finishTime;
  final int secondsToFinish;
  final int numCorrect;
  final int numTotal;
  final List<GetAttemptsForQuizQuizAttemptsQuestionAttempts> questionAttempts;
  GetAttemptsForQuizQuizAttempts.fromJson(dynamic json):
  
  id = nativeFromJson<String>(json['id']),
  finishTime = Timestamp.fromJson(json['finishTime']),
  secondsToFinish = nativeFromJson<int>(json['secondsToFinish']),
  numCorrect = nativeFromJson<int>(json['numCorrect']),
  numTotal = nativeFromJson<int>(json['numTotal']),
  questionAttempts = (json['questionAttempts'] as List<dynamic>)
        .map((e) => GetAttemptsForQuizQuizAttemptsQuestionAttempts.fromJson(e))
        .toList();
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final GetAttemptsForQuizQuizAttempts otherTyped = other as GetAttemptsForQuizQuizAttempts;
    return id == otherTyped.id && 
    finishTime == otherTyped.finishTime && 
    secondsToFinish == otherTyped.secondsToFinish && 
    numCorrect == otherTyped.numCorrect && 
    numTotal == otherTyped.numTotal && 
    questionAttempts == otherTyped.questionAttempts;
    
  }
  @override
  int get hashCode => Object.hashAll([id.hashCode, finishTime.hashCode, secondsToFinish.hashCode, numCorrect.hashCode, numTotal.hashCode, questionAttempts.hashCode]);
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['id'] = nativeToJson<String>(id);
    json['finishTime'] = finishTime.toJson();
    json['secondsToFinish'] = nativeToJson<int>(secondsToFinish);
    json['numCorrect'] = nativeToJson<int>(numCorrect);
    json['numTotal'] = nativeToJson<int>(numTotal);
    json['questionAttempts'] = questionAttempts.map((e) => e.toJson()).toList();
    return json;
  }

  GetAttemptsForQuizQuizAttempts({
    required this.id,
    required this.finishTime,
    required this.secondsToFinish,
    required this.numCorrect,
    required this.numTotal,
    required this.questionAttempts,
  });
}

@immutable
class GetAttemptsForQuizQuizAttemptsQuestionAttempts {
  final String prompt;
  final bool correct;
  GetAttemptsForQuizQuizAttemptsQuestionAttempts.fromJson(dynamic json):
  
  prompt = nativeFromJson<String>(json['prompt']),
  correct = nativeFromJson<bool>(json['correct']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final GetAttemptsForQuizQuizAttemptsQuestionAttempts otherTyped = other as GetAttemptsForQuizQuizAttemptsQuestionAttempts;
    return prompt == otherTyped.prompt && 
    correct == otherTyped.correct;
    
  }
  @override
  int get hashCode => Object.hashAll([prompt.hashCode, correct.hashCode]);
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['prompt'] = nativeToJson<String>(prompt);
    json['correct'] = nativeToJson<bool>(correct);
    return json;
  }

  GetAttemptsForQuizQuizAttemptsQuestionAttempts({
    required this.prompt,
    required this.correct,
  });
}

@immutable
class GetAttemptsForQuizData {
  final List<GetAttemptsForQuizQuizAttempts> quizAttempts;
  GetAttemptsForQuizData.fromJson(dynamic json):
  
  quizAttempts = (json['quizAttempts'] as List<dynamic>)
        .map((e) => GetAttemptsForQuizQuizAttempts.fromJson(e))
        .toList();
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final GetAttemptsForQuizData otherTyped = other as GetAttemptsForQuizData;
    return quizAttempts == otherTyped.quizAttempts;
    
  }
  @override
  int get hashCode => quizAttempts.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['quizAttempts'] = quizAttempts.map((e) => e.toJson()).toList();
    return json;
  }

  GetAttemptsForQuizData({
    required this.quizAttempts,
  });
}

@immutable
class GetAttemptsForQuizVariables {
  final String quizId;
  @Deprecated('fromJson is deprecated for Variable classes as they are no longer required for deserialization.')
  GetAttemptsForQuizVariables.fromJson(Map<String, dynamic> json):
  
  quizId = nativeFromJson<String>(json['quizId']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final GetAttemptsForQuizVariables otherTyped = other as GetAttemptsForQuizVariables;
    return quizId == otherTyped.quizId;
    
  }
  @override
  int get hashCode => quizId.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['quizId'] = nativeToJson<String>(quizId);
    return json;
  }

  GetAttemptsForQuizVariables({
    required this.quizId,
  });
}

