library dataconnect_generated;
import 'package:firebase_data_connect/firebase_data_connect.dart';
import 'package:flutter/foundation.dart';
import 'dart:convert';

part 'create_quiz.dart';

part 'delete_quiz.dart';

part 'create_question.dart';

part 'create_quiz_attempt.dart';

part 'create_question_attempt.dart';

part 'update_my_quiz_usernames.dart';

part 'rate_quiz.dart';

part 'list_quizzes.dart';

part 'get_quiz.dart';

part 'get_my_rating_for_quiz.dart';

part 'get_my_published_quizzes.dart';

part 'get_attempts_for_quiz.dart';







class QuizConnector {
  
  
  CreateQuizVariablesBuilder createQuiz ({required String title, required String description, required String createdByUsername, }) {
    return CreateQuizVariablesBuilder(dataConnect, title: title,description: description,createdByUsername: createdByUsername,);
  }
  
  
  DeleteQuizVariablesBuilder deleteQuiz ({required String id, }) {
    return DeleteQuizVariablesBuilder(dataConnect, id: id,);
  }
  
  
  CreateQuestionVariablesBuilder createQuestion ({required String quizId, required String prompt, required String rightAnswer, required List<String> wrongAnswers, }) {
    return CreateQuestionVariablesBuilder(dataConnect, quizId: quizId,prompt: prompt,rightAnswer: rightAnswer,wrongAnswers: wrongAnswers,);
  }
  
  
  CreateQuizAttemptVariablesBuilder createQuizAttempt ({required String quizId, required Timestamp finishTime, required int secondsToFinish, required int numCorrect, required int numTotal, }) {
    return CreateQuizAttemptVariablesBuilder(dataConnect, quizId: quizId,finishTime: finishTime,secondsToFinish: secondsToFinish,numCorrect: numCorrect,numTotal: numTotal,);
  }
  
  
  CreateQuestionAttemptVariablesBuilder createQuestionAttempt ({required String quizAttemptId, required String prompt, required bool correct, }) {
    return CreateQuestionAttemptVariablesBuilder(dataConnect, quizAttemptId: quizAttemptId,prompt: prompt,correct: correct,);
  }
  
  
  UpdateMyQuizUsernamesVariablesBuilder updateMyQuizUsernames ({required String username, }) {
    return UpdateMyQuizUsernamesVariablesBuilder(dataConnect, username: username,);
  }
  
  
  RateQuizVariablesBuilder rateQuiz ({required String quizId, required int rating, }) {
    return RateQuizVariablesBuilder(dataConnect, quizId: quizId,rating: rating,);
  }
  
  
  ListQuizzesVariablesBuilder listQuizzes () {
    return ListQuizzesVariablesBuilder(dataConnect, );
  }
  
  
  GetQuizVariablesBuilder getQuiz ({required String id, }) {
    return GetQuizVariablesBuilder(dataConnect, id: id,);
  }
  
  
  GetMyRatingForQuizVariablesBuilder getMyRatingForQuiz ({required String quizId, }) {
    return GetMyRatingForQuizVariablesBuilder(dataConnect, quizId: quizId,);
  }
  
  
  GetMyPublishedQuizzesVariablesBuilder getMyPublishedQuizzes () {
    return GetMyPublishedQuizzesVariablesBuilder(dataConnect, );
  }
  
  
  GetAttemptsForQuizVariablesBuilder getAttemptsForQuiz ({required String quizId, }) {
    return GetAttemptsForQuizVariablesBuilder(dataConnect, quizId: quizId,);
  }
  

  static ConnectorConfig connectorConfig = ConnectorConfig(
    'us-east4',
    'quiz',
    'quizapp',
  );

  QuizConnector({required this.dataConnect});
  static QuizConnector get instance {
    
    CacheSettings cacheSettings = CacheSettings(
      maxAge: Duration(milliseconds:0),
      storage: CacheStorage.persistent,
    );
    
    return QuizConnector(
        dataConnect: FirebaseDataConnect.instanceFor(
            connectorConfig: connectorConfig,
            
            cacheSettings: cacheSettings,
            
            sdkType: CallerSDKType.generated));
  }

  FirebaseDataConnect dataConnect;
}
