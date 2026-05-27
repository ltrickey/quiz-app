part of 'generated.dart';

class UpdateMyQuizUsernamesVariablesBuilder {
  String username;

  final FirebaseDataConnect _dataConnect;
  UpdateMyQuizUsernamesVariablesBuilder(this._dataConnect, {required  this.username,});
  Deserializer<UpdateMyQuizUsernamesData> dataDeserializer = (dynamic json)  => UpdateMyQuizUsernamesData.fromJson(jsonDecode(json));
  Serializer<UpdateMyQuizUsernamesVariables> varsSerializer = (UpdateMyQuizUsernamesVariables vars) => jsonEncode(vars.toJson());
  Future<OperationResult<UpdateMyQuizUsernamesData, UpdateMyQuizUsernamesVariables>> execute() {
    return ref().execute();
  }

  MutationRef<UpdateMyQuizUsernamesData, UpdateMyQuizUsernamesVariables> ref() {
    UpdateMyQuizUsernamesVariables vars= UpdateMyQuizUsernamesVariables(username: username,);
    return _dataConnect.mutation("UpdateMyQuizUsernames", dataDeserializer, varsSerializer, vars);
  }
}

@immutable
class UpdateMyQuizUsernamesData {
  final int quiz_updateMany;
  UpdateMyQuizUsernamesData.fromJson(dynamic json):
  
  quiz_updateMany = nativeFromJson<int>(json['quiz_updateMany']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final UpdateMyQuizUsernamesData otherTyped = other as UpdateMyQuizUsernamesData;
    return quiz_updateMany == otherTyped.quiz_updateMany;
    
  }
  @override
  int get hashCode => quiz_updateMany.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['quiz_updateMany'] = nativeToJson<int>(quiz_updateMany);
    return json;
  }

  UpdateMyQuizUsernamesData({
    required this.quiz_updateMany,
  });
}

@immutable
class UpdateMyQuizUsernamesVariables {
  final String username;
  @Deprecated('fromJson is deprecated for Variable classes as they are no longer required for deserialization.')
  UpdateMyQuizUsernamesVariables.fromJson(Map<String, dynamic> json):
  
  username = nativeFromJson<String>(json['username']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final UpdateMyQuizUsernamesVariables otherTyped = other as UpdateMyQuizUsernamesVariables;
    return username == otherTyped.username;
    
  }
  @override
  int get hashCode => username.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['username'] = nativeToJson<String>(username);
    return json;
  }

  UpdateMyQuizUsernamesVariables({
    required this.username,
  });
}

