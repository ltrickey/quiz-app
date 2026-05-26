part of 'generated.dart';

class CreateQuestionAttemptVariablesBuilder {
  String quizAttemptId;
  String prompt;
  bool correct;

  final FirebaseDataConnect _dataConnect;
  CreateQuestionAttemptVariablesBuilder(this._dataConnect, {required  this.quizAttemptId,required  this.prompt,required  this.correct,});
  Deserializer<CreateQuestionAttemptData> dataDeserializer = (dynamic json)  => CreateQuestionAttemptData.fromJson(jsonDecode(json));
  Serializer<CreateQuestionAttemptVariables> varsSerializer = (CreateQuestionAttemptVariables vars) => jsonEncode(vars.toJson());
  Future<OperationResult<CreateQuestionAttemptData, CreateQuestionAttemptVariables>> execute() {
    return ref().execute();
  }

  MutationRef<CreateQuestionAttemptData, CreateQuestionAttemptVariables> ref() {
    CreateQuestionAttemptVariables vars= CreateQuestionAttemptVariables(quizAttemptId: quizAttemptId,prompt: prompt,correct: correct,);
    return _dataConnect.mutation("CreateQuestionAttempt", dataDeserializer, varsSerializer, vars);
  }
}

@immutable
class CreateQuestionAttemptQuestionAttemptInsert {
  final String id;
  CreateQuestionAttemptQuestionAttemptInsert.fromJson(dynamic json):
  
  id = nativeFromJson<String>(json['id']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final CreateQuestionAttemptQuestionAttemptInsert otherTyped = other as CreateQuestionAttemptQuestionAttemptInsert;
    return id == otherTyped.id;
    
  }
  @override
  int get hashCode => id.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['id'] = nativeToJson<String>(id);
    return json;
  }

  CreateQuestionAttemptQuestionAttemptInsert({
    required this.id,
  });
}

@immutable
class CreateQuestionAttemptData {
  final CreateQuestionAttemptQuestionAttemptInsert questionAttempt_insert;
  CreateQuestionAttemptData.fromJson(dynamic json):
  
  questionAttempt_insert = CreateQuestionAttemptQuestionAttemptInsert.fromJson(json['questionAttempt_insert']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final CreateQuestionAttemptData otherTyped = other as CreateQuestionAttemptData;
    return questionAttempt_insert == otherTyped.questionAttempt_insert;
    
  }
  @override
  int get hashCode => questionAttempt_insert.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['questionAttempt_insert'] = questionAttempt_insert.toJson();
    return json;
  }

  CreateQuestionAttemptData({
    required this.questionAttempt_insert,
  });
}

@immutable
class CreateQuestionAttemptVariables {
  final String quizAttemptId;
  final String prompt;
  final bool correct;
  @Deprecated('fromJson is deprecated for Variable classes as they are no longer required for deserialization.')
  CreateQuestionAttemptVariables.fromJson(Map<String, dynamic> json):
  
  quizAttemptId = nativeFromJson<String>(json['quizAttemptId']),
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

    final CreateQuestionAttemptVariables otherTyped = other as CreateQuestionAttemptVariables;
    return quizAttemptId == otherTyped.quizAttemptId && 
    prompt == otherTyped.prompt && 
    correct == otherTyped.correct;
    
  }
  @override
  int get hashCode => Object.hashAll([quizAttemptId.hashCode, prompt.hashCode, correct.hashCode]);
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['quizAttemptId'] = nativeToJson<String>(quizAttemptId);
    json['prompt'] = nativeToJson<String>(prompt);
    json['correct'] = nativeToJson<bool>(correct);
    return json;
  }

  CreateQuestionAttemptVariables({
    required this.quizAttemptId,
    required this.prompt,
    required this.correct,
  });
}

