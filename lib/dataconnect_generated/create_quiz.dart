part of 'generated.dart';

class CreateQuizVariablesBuilder {
  String title;
  String description;
  Optional<int> _quizTime = Optional.optional(nativeFromJson, nativeToJson);
  String createdByUsername;

  final FirebaseDataConnect _dataConnect;  CreateQuizVariablesBuilder quizTime(int? t) {
   _quizTime.value = t;
   return this;
  }

  CreateQuizVariablesBuilder(this._dataConnect, {required  this.title,required  this.description,required  this.createdByUsername,});
  Deserializer<CreateQuizData> dataDeserializer = (dynamic json)  => CreateQuizData.fromJson(jsonDecode(json));
  Serializer<CreateQuizVariables> varsSerializer = (CreateQuizVariables vars) => jsonEncode(vars.toJson());
  Future<OperationResult<CreateQuizData, CreateQuizVariables>> execute() {
    return ref().execute();
  }

  MutationRef<CreateQuizData, CreateQuizVariables> ref() {
    CreateQuizVariables vars= CreateQuizVariables(title: title,description: description,quizTime: _quizTime,createdByUsername: createdByUsername,);
    return _dataConnect.mutation("CreateQuiz", dataDeserializer, varsSerializer, vars);
  }
}

@immutable
class CreateQuizQuizInsert {
  final String id;
  CreateQuizQuizInsert.fromJson(dynamic json):
  
  id = nativeFromJson<String>(json['id']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final CreateQuizQuizInsert otherTyped = other as CreateQuizQuizInsert;
    return id == otherTyped.id;
    
  }
  @override
  int get hashCode => id.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['id'] = nativeToJson<String>(id);
    return json;
  }

  CreateQuizQuizInsert({
    required this.id,
  });
}

@immutable
class CreateQuizData {
  final CreateQuizQuizInsert quiz_insert;
  CreateQuizData.fromJson(dynamic json):
  
  quiz_insert = CreateQuizQuizInsert.fromJson(json['quiz_insert']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final CreateQuizData otherTyped = other as CreateQuizData;
    return quiz_insert == otherTyped.quiz_insert;
    
  }
  @override
  int get hashCode => quiz_insert.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['quiz_insert'] = quiz_insert.toJson();
    return json;
  }

  CreateQuizData({
    required this.quiz_insert,
  });
}

@immutable
class CreateQuizVariables {
  final String title;
  final String description;
  late final Optional<int>quizTime;
  final String createdByUsername;
  @Deprecated('fromJson is deprecated for Variable classes as they are no longer required for deserialization.')
  CreateQuizVariables.fromJson(Map<String, dynamic> json):
  
  title = nativeFromJson<String>(json['title']),
  description = nativeFromJson<String>(json['description']),
  createdByUsername = nativeFromJson<String>(json['createdByUsername']) {
  
  
  
  
    quizTime = Optional.optional(nativeFromJson, nativeToJson);
    quizTime.value = json['quizTime'] == null ? null : nativeFromJson<int>(json['quizTime']);
  
  
  }
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final CreateQuizVariables otherTyped = other as CreateQuizVariables;
    return title == otherTyped.title && 
    description == otherTyped.description && 
    quizTime == otherTyped.quizTime && 
    createdByUsername == otherTyped.createdByUsername;
    
  }
  @override
  int get hashCode => Object.hashAll([title.hashCode, description.hashCode, quizTime.hashCode, createdByUsername.hashCode]);
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['title'] = nativeToJson<String>(title);
    json['description'] = nativeToJson<String>(description);
    if(quizTime.state == OptionalState.set) {
      json['quizTime'] = quizTime.toJson();
    }
    json['createdByUsername'] = nativeToJson<String>(createdByUsername);
    return json;
  }

  CreateQuizVariables({
    required this.title,
    required this.description,
    required this.quizTime,
    required this.createdByUsername,
  });
}

