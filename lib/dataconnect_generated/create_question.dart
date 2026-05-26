part of 'generated.dart';

class CreateQuestionVariablesBuilder {
  String quizId;
  String prompt;
  String rightAnswer;
  List<String> wrongAnswers;

  final FirebaseDataConnect _dataConnect;
  CreateQuestionVariablesBuilder(this._dataConnect, {required  this.quizId,required  this.prompt,required  this.rightAnswer,required  this.wrongAnswers,});
  Deserializer<CreateQuestionData> dataDeserializer = (dynamic json)  => CreateQuestionData.fromJson(jsonDecode(json));
  Serializer<CreateQuestionVariables> varsSerializer = (CreateQuestionVariables vars) => jsonEncode(vars.toJson());
  Future<OperationResult<CreateQuestionData, CreateQuestionVariables>> execute() {
    return ref().execute();
  }

  MutationRef<CreateQuestionData, CreateQuestionVariables> ref() {
    CreateQuestionVariables vars= CreateQuestionVariables(quizId: quizId,prompt: prompt,rightAnswer: rightAnswer,wrongAnswers: wrongAnswers,);
    return _dataConnect.mutation("CreateQuestion", dataDeserializer, varsSerializer, vars);
  }
}

@immutable
class CreateQuestionQuestionInsert {
  final String id;
  CreateQuestionQuestionInsert.fromJson(dynamic json):
  
  id = nativeFromJson<String>(json['id']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final CreateQuestionQuestionInsert otherTyped = other as CreateQuestionQuestionInsert;
    return id == otherTyped.id;
    
  }
  @override
  int get hashCode => id.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['id'] = nativeToJson<String>(id);
    return json;
  }

  CreateQuestionQuestionInsert({
    required this.id,
  });
}

@immutable
class CreateQuestionData {
  final CreateQuestionQuestionInsert question_insert;
  CreateQuestionData.fromJson(dynamic json):
  
  question_insert = CreateQuestionQuestionInsert.fromJson(json['question_insert']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final CreateQuestionData otherTyped = other as CreateQuestionData;
    return question_insert == otherTyped.question_insert;
    
  }
  @override
  int get hashCode => question_insert.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['question_insert'] = question_insert.toJson();
    return json;
  }

  CreateQuestionData({
    required this.question_insert,
  });
}

@immutable
class CreateQuestionVariables {
  final String quizId;
  final String prompt;
  final String rightAnswer;
  final List<String> wrongAnswers;
  @Deprecated('fromJson is deprecated for Variable classes as they are no longer required for deserialization.')
  CreateQuestionVariables.fromJson(Map<String, dynamic> json):
  
  quizId = nativeFromJson<String>(json['quizId']),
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

    final CreateQuestionVariables otherTyped = other as CreateQuestionVariables;
    return quizId == otherTyped.quizId && 
    prompt == otherTyped.prompt && 
    rightAnswer == otherTyped.rightAnswer && 
    wrongAnswers == otherTyped.wrongAnswers;
    
  }
  @override
  int get hashCode => Object.hashAll([quizId.hashCode, prompt.hashCode, rightAnswer.hashCode, wrongAnswers.hashCode]);
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['quizId'] = nativeToJson<String>(quizId);
    json['prompt'] = nativeToJson<String>(prompt);
    json['rightAnswer'] = nativeToJson<String>(rightAnswer);
    json['wrongAnswers'] = wrongAnswers.map((e) => nativeToJson<String>(e)).toList();
    return json;
  }

  CreateQuestionVariables({
    required this.quizId,
    required this.prompt,
    required this.rightAnswer,
    required this.wrongAnswers,
  });
}

