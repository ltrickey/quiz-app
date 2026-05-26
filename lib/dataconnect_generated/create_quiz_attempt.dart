part of 'generated.dart';

class CreateQuizAttemptVariablesBuilder {
  String quizId;
  Timestamp finishTime;
  int secondsToFinish;
  int numCorrect;
  int numTotal;

  final FirebaseDataConnect _dataConnect;
  CreateQuizAttemptVariablesBuilder(this._dataConnect, {required  this.quizId,required  this.finishTime,required  this.secondsToFinish,required  this.numCorrect,required  this.numTotal,});
  Deserializer<CreateQuizAttemptData> dataDeserializer = (dynamic json)  => CreateQuizAttemptData.fromJson(jsonDecode(json));
  Serializer<CreateQuizAttemptVariables> varsSerializer = (CreateQuizAttemptVariables vars) => jsonEncode(vars.toJson());
  Future<OperationResult<CreateQuizAttemptData, CreateQuizAttemptVariables>> execute() {
    return ref().execute();
  }

  MutationRef<CreateQuizAttemptData, CreateQuizAttemptVariables> ref() {
    CreateQuizAttemptVariables vars= CreateQuizAttemptVariables(quizId: quizId,finishTime: finishTime,secondsToFinish: secondsToFinish,numCorrect: numCorrect,numTotal: numTotal,);
    return _dataConnect.mutation("CreateQuizAttempt", dataDeserializer, varsSerializer, vars);
  }
}

@immutable
class CreateQuizAttemptQuizAttemptInsert {
  final String id;
  CreateQuizAttemptQuizAttemptInsert.fromJson(dynamic json):
  
  id = nativeFromJson<String>(json['id']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final CreateQuizAttemptQuizAttemptInsert otherTyped = other as CreateQuizAttemptQuizAttemptInsert;
    return id == otherTyped.id;
    
  }
  @override
  int get hashCode => id.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['id'] = nativeToJson<String>(id);
    return json;
  }

  CreateQuizAttemptQuizAttemptInsert({
    required this.id,
  });
}

@immutable
class CreateQuizAttemptData {
  final CreateQuizAttemptQuizAttemptInsert quizAttempt_insert;
  CreateQuizAttemptData.fromJson(dynamic json):
  
  quizAttempt_insert = CreateQuizAttemptQuizAttemptInsert.fromJson(json['quizAttempt_insert']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final CreateQuizAttemptData otherTyped = other as CreateQuizAttemptData;
    return quizAttempt_insert == otherTyped.quizAttempt_insert;
    
  }
  @override
  int get hashCode => quizAttempt_insert.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['quizAttempt_insert'] = quizAttempt_insert.toJson();
    return json;
  }

  CreateQuizAttemptData({
    required this.quizAttempt_insert,
  });
}

@immutable
class CreateQuizAttemptVariables {
  final String quizId;
  final Timestamp finishTime;
  final int secondsToFinish;
  final int numCorrect;
  final int numTotal;
  @Deprecated('fromJson is deprecated for Variable classes as they are no longer required for deserialization.')
  CreateQuizAttemptVariables.fromJson(Map<String, dynamic> json):
  
  quizId = nativeFromJson<String>(json['quizId']),
  finishTime = Timestamp.fromJson(json['finishTime']),
  secondsToFinish = nativeFromJson<int>(json['secondsToFinish']),
  numCorrect = nativeFromJson<int>(json['numCorrect']),
  numTotal = nativeFromJson<int>(json['numTotal']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final CreateQuizAttemptVariables otherTyped = other as CreateQuizAttemptVariables;
    return quizId == otherTyped.quizId && 
    finishTime == otherTyped.finishTime && 
    secondsToFinish == otherTyped.secondsToFinish && 
    numCorrect == otherTyped.numCorrect && 
    numTotal == otherTyped.numTotal;
    
  }
  @override
  int get hashCode => Object.hashAll([quizId.hashCode, finishTime.hashCode, secondsToFinish.hashCode, numCorrect.hashCode, numTotal.hashCode]);
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['quizId'] = nativeToJson<String>(quizId);
    json['finishTime'] = finishTime.toJson();
    json['secondsToFinish'] = nativeToJson<int>(secondsToFinish);
    json['numCorrect'] = nativeToJson<int>(numCorrect);
    json['numTotal'] = nativeToJson<int>(numTotal);
    return json;
  }

  CreateQuizAttemptVariables({
    required this.quizId,
    required this.finishTime,
    required this.secondsToFinish,
    required this.numCorrect,
    required this.numTotal,
  });
}

