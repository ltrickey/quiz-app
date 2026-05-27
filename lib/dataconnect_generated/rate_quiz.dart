part of 'generated.dart';

class RateQuizVariablesBuilder {
  String quizId;
  int rating;

  final FirebaseDataConnect _dataConnect;
  RateQuizVariablesBuilder(this._dataConnect, {required  this.quizId,required  this.rating,});
  Deserializer<RateQuizData> dataDeserializer = (dynamic json)  => RateQuizData.fromJson(jsonDecode(json));
  Serializer<RateQuizVariables> varsSerializer = (RateQuizVariables vars) => jsonEncode(vars.toJson());
  Future<OperationResult<RateQuizData, RateQuizVariables>> execute() {
    return ref().execute();
  }

  MutationRef<RateQuizData, RateQuizVariables> ref() {
    RateQuizVariables vars= RateQuizVariables(quizId: quizId,rating: rating,);
    return _dataConnect.mutation("RateQuiz", dataDeserializer, varsSerializer, vars);
  }
}

@immutable
class RateQuizQuizRatingUpsert {
  final String quizId;
  final String userId;
  RateQuizQuizRatingUpsert.fromJson(dynamic json):
  
  quizId = nativeFromJson<String>(json['quizId']),
  userId = nativeFromJson<String>(json['userId']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final RateQuizQuizRatingUpsert otherTyped = other as RateQuizQuizRatingUpsert;
    return quizId == otherTyped.quizId && 
    userId == otherTyped.userId;
    
  }
  @override
  int get hashCode => Object.hashAll([quizId.hashCode, userId.hashCode]);
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['quizId'] = nativeToJson<String>(quizId);
    json['userId'] = nativeToJson<String>(userId);
    return json;
  }

  RateQuizQuizRatingUpsert({
    required this.quizId,
    required this.userId,
  });
}

@immutable
class RateQuizData {
  final RateQuizQuizRatingUpsert quizRating_upsert;
  RateQuizData.fromJson(dynamic json):
  
  quizRating_upsert = RateQuizQuizRatingUpsert.fromJson(json['quizRating_upsert']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final RateQuizData otherTyped = other as RateQuizData;
    return quizRating_upsert == otherTyped.quizRating_upsert;
    
  }
  @override
  int get hashCode => quizRating_upsert.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['quizRating_upsert'] = quizRating_upsert.toJson();
    return json;
  }

  RateQuizData({
    required this.quizRating_upsert,
  });
}

@immutable
class RateQuizVariables {
  final String quizId;
  final int rating;
  @Deprecated('fromJson is deprecated for Variable classes as they are no longer required for deserialization.')
  RateQuizVariables.fromJson(Map<String, dynamic> json):
  
  quizId = nativeFromJson<String>(json['quizId']),
  rating = nativeFromJson<int>(json['rating']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final RateQuizVariables otherTyped = other as RateQuizVariables;
    return quizId == otherTyped.quizId && 
    rating == otherTyped.rating;
    
  }
  @override
  int get hashCode => Object.hashAll([quizId.hashCode, rating.hashCode]);
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['quizId'] = nativeToJson<String>(quizId);
    json['rating'] = nativeToJson<int>(rating);
    return json;
  }

  RateQuizVariables({
    required this.quizId,
    required this.rating,
  });
}

