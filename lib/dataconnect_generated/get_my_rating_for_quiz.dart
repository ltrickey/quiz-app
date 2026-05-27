part of 'generated.dart';

class GetMyRatingForQuizVariablesBuilder {
  String quizId;

  final FirebaseDataConnect _dataConnect;
  GetMyRatingForQuizVariablesBuilder(this._dataConnect, {required  this.quizId,});
  Deserializer<GetMyRatingForQuizData> dataDeserializer = (dynamic json)  => GetMyRatingForQuizData.fromJson(jsonDecode(json));
  Serializer<GetMyRatingForQuizVariables> varsSerializer = (GetMyRatingForQuizVariables vars) => jsonEncode(vars.toJson());
  Future<QueryResult<GetMyRatingForQuizData, GetMyRatingForQuizVariables>> execute({QueryFetchPolicy fetchPolicy = QueryFetchPolicy.preferCache}) {
    return ref().execute(fetchPolicy: fetchPolicy);
  }

  QueryRef<GetMyRatingForQuizData, GetMyRatingForQuizVariables> ref() {
    GetMyRatingForQuizVariables vars= GetMyRatingForQuizVariables(quizId: quizId,);
    return _dataConnect.query("GetMyRatingForQuiz", dataDeserializer, varsSerializer, vars);
  }
}

@immutable
class GetMyRatingForQuizQuizRatings {
  final int rating;
  GetMyRatingForQuizQuizRatings.fromJson(dynamic json):
  
  rating = nativeFromJson<int>(json['rating']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final GetMyRatingForQuizQuizRatings otherTyped = other as GetMyRatingForQuizQuizRatings;
    return rating == otherTyped.rating;
    
  }
  @override
  int get hashCode => rating.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['rating'] = nativeToJson<int>(rating);
    return json;
  }

  GetMyRatingForQuizQuizRatings({
    required this.rating,
  });
}

@immutable
class GetMyRatingForQuizData {
  final List<GetMyRatingForQuizQuizRatings> quizRatings;
  GetMyRatingForQuizData.fromJson(dynamic json):
  
  quizRatings = (json['quizRatings'] as List<dynamic>)
        .map((e) => GetMyRatingForQuizQuizRatings.fromJson(e))
        .toList();
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final GetMyRatingForQuizData otherTyped = other as GetMyRatingForQuizData;
    return quizRatings == otherTyped.quizRatings;
    
  }
  @override
  int get hashCode => quizRatings.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['quizRatings'] = quizRatings.map((e) => e.toJson()).toList();
    return json;
  }

  GetMyRatingForQuizData({
    required this.quizRatings,
  });
}

@immutable
class GetMyRatingForQuizVariables {
  final String quizId;
  @Deprecated('fromJson is deprecated for Variable classes as they are no longer required for deserialization.')
  GetMyRatingForQuizVariables.fromJson(Map<String, dynamic> json):
  
  quizId = nativeFromJson<String>(json['quizId']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final GetMyRatingForQuizVariables otherTyped = other as GetMyRatingForQuizVariables;
    return quizId == otherTyped.quizId;
    
  }
  @override
  int get hashCode => quizId.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['quizId'] = nativeToJson<String>(quizId);
    return json;
  }

  GetMyRatingForQuizVariables({
    required this.quizId,
  });
}

