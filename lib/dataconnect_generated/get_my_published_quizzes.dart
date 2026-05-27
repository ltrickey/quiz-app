part of 'generated.dart';

class GetMyPublishedQuizzesVariablesBuilder {
  
  final FirebaseDataConnect _dataConnect;
  GetMyPublishedQuizzesVariablesBuilder(this._dataConnect, );
  Deserializer<GetMyPublishedQuizzesData> dataDeserializer = (dynamic json)  => GetMyPublishedQuizzesData.fromJson(jsonDecode(json));
  
  Future<QueryResult<GetMyPublishedQuizzesData, void>> execute({QueryFetchPolicy fetchPolicy = QueryFetchPolicy.preferCache}) {
    return ref().execute(fetchPolicy: fetchPolicy);
  }

  QueryRef<GetMyPublishedQuizzesData, void> ref() {
    
    return _dataConnect.query("GetMyPublishedQuizzes", dataDeserializer, emptySerializer, null);
  }
}

@immutable
class GetMyPublishedQuizzesQuizzes {
  final String id;
  final String title;
  final Timestamp createdAt;
  final List<GetMyPublishedQuizzesQuizzesQuizAttemptsOnQuiz> quizAttempts_on_quiz;
  final List<GetMyPublishedQuizzesQuizzesQuizRatingsOnQuiz> quizRatings_on_quiz;
  GetMyPublishedQuizzesQuizzes.fromJson(dynamic json):
  
  id = nativeFromJson<String>(json['id']),
  title = nativeFromJson<String>(json['title']),
  createdAt = Timestamp.fromJson(json['createdAt']),
  quizAttempts_on_quiz = (json['quizAttempts_on_quiz'] as List<dynamic>)
        .map((e) => GetMyPublishedQuizzesQuizzesQuizAttemptsOnQuiz.fromJson(e))
        .toList(),
  quizRatings_on_quiz = (json['quizRatings_on_quiz'] as List<dynamic>)
        .map((e) => GetMyPublishedQuizzesQuizzesQuizRatingsOnQuiz.fromJson(e))
        .toList();
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final GetMyPublishedQuizzesQuizzes otherTyped = other as GetMyPublishedQuizzesQuizzes;
    return id == otherTyped.id && 
    title == otherTyped.title && 
    createdAt == otherTyped.createdAt && 
    quizAttempts_on_quiz == otherTyped.quizAttempts_on_quiz && 
    quizRatings_on_quiz == otherTyped.quizRatings_on_quiz;
    
  }
  @override
  int get hashCode => Object.hashAll([id.hashCode, title.hashCode, createdAt.hashCode, quizAttempts_on_quiz.hashCode, quizRatings_on_quiz.hashCode]);
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['id'] = nativeToJson<String>(id);
    json['title'] = nativeToJson<String>(title);
    json['createdAt'] = createdAt.toJson();
    json['quizAttempts_on_quiz'] = quizAttempts_on_quiz.map((e) => e.toJson()).toList();
    json['quizRatings_on_quiz'] = quizRatings_on_quiz.map((e) => e.toJson()).toList();
    return json;
  }

  GetMyPublishedQuizzesQuizzes({
    required this.id,
    required this.title,
    required this.createdAt,
    required this.quizAttempts_on_quiz,
    required this.quizRatings_on_quiz,
  });
}

@immutable
class GetMyPublishedQuizzesQuizzesQuizAttemptsOnQuiz {
  final int numCorrect;
  final int numTotal;
  GetMyPublishedQuizzesQuizzesQuizAttemptsOnQuiz.fromJson(dynamic json):
  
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

    final GetMyPublishedQuizzesQuizzesQuizAttemptsOnQuiz otherTyped = other as GetMyPublishedQuizzesQuizzesQuizAttemptsOnQuiz;
    return numCorrect == otherTyped.numCorrect && 
    numTotal == otherTyped.numTotal;
    
  }
  @override
  int get hashCode => Object.hashAll([numCorrect.hashCode, numTotal.hashCode]);
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['numCorrect'] = nativeToJson<int>(numCorrect);
    json['numTotal'] = nativeToJson<int>(numTotal);
    return json;
  }

  GetMyPublishedQuizzesQuizzesQuizAttemptsOnQuiz({
    required this.numCorrect,
    required this.numTotal,
  });
}

@immutable
class GetMyPublishedQuizzesQuizzesQuizRatingsOnQuiz {
  final int rating;
  GetMyPublishedQuizzesQuizzesQuizRatingsOnQuiz.fromJson(dynamic json):
  
  rating = nativeFromJson<int>(json['rating']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final GetMyPublishedQuizzesQuizzesQuizRatingsOnQuiz otherTyped = other as GetMyPublishedQuizzesQuizzesQuizRatingsOnQuiz;
    return rating == otherTyped.rating;
    
  }
  @override
  int get hashCode => rating.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['rating'] = nativeToJson<int>(rating);
    return json;
  }

  GetMyPublishedQuizzesQuizzesQuizRatingsOnQuiz({
    required this.rating,
  });
}

@immutable
class GetMyPublishedQuizzesData {
  final List<GetMyPublishedQuizzesQuizzes> quizzes;
  GetMyPublishedQuizzesData.fromJson(dynamic json):
  
  quizzes = (json['quizzes'] as List<dynamic>)
        .map((e) => GetMyPublishedQuizzesQuizzes.fromJson(e))
        .toList();
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final GetMyPublishedQuizzesData otherTyped = other as GetMyPublishedQuizzesData;
    return quizzes == otherTyped.quizzes;
    
  }
  @override
  int get hashCode => quizzes.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['quizzes'] = quizzes.map((e) => e.toJson()).toList();
    return json;
  }

  GetMyPublishedQuizzesData({
    required this.quizzes,
  });
}

