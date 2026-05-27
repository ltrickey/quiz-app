part of 'generated.dart';

class DeleteQuizVariablesBuilder {
  String id;

  final FirebaseDataConnect _dataConnect;
  DeleteQuizVariablesBuilder(this._dataConnect, {required  this.id,});
  Deserializer<DeleteQuizData> dataDeserializer = (dynamic json)  => DeleteQuizData.fromJson(jsonDecode(json));
  Serializer<DeleteQuizVariables> varsSerializer = (DeleteQuizVariables vars) => jsonEncode(vars.toJson());
  Future<OperationResult<DeleteQuizData, DeleteQuizVariables>> execute() {
    return ref().execute();
  }

  MutationRef<DeleteQuizData, DeleteQuizVariables> ref() {
    DeleteQuizVariables vars= DeleteQuizVariables(id: id,);
    return _dataConnect.mutation("DeleteQuiz", dataDeserializer, varsSerializer, vars);
  }
}

@immutable
class DeleteQuizData {
  final int quiz_deleteMany;
  DeleteQuizData.fromJson(dynamic json):
  
  quiz_deleteMany = nativeFromJson<int>(json['quiz_deleteMany']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final DeleteQuizData otherTyped = other as DeleteQuizData;
    return quiz_deleteMany == otherTyped.quiz_deleteMany;
    
  }
  @override
  int get hashCode => quiz_deleteMany.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['quiz_deleteMany'] = nativeToJson<int>(quiz_deleteMany);
    return json;
  }

  DeleteQuizData({
    required this.quiz_deleteMany,
  });
}

@immutable
class DeleteQuizVariables {
  final String id;
  @Deprecated('fromJson is deprecated for Variable classes as they are no longer required for deserialization.')
  DeleteQuizVariables.fromJson(Map<String, dynamic> json):
  
  id = nativeFromJson<String>(json['id']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final DeleteQuizVariables otherTyped = other as DeleteQuizVariables;
    return id == otherTyped.id;
    
  }
  @override
  int get hashCode => id.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['id'] = nativeToJson<String>(id);
    return json;
  }

  DeleteQuizVariables({
    required this.id,
  });
}

