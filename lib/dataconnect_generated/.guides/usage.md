# Basic Usage

```dart
QuizConnector.instance.CreateQuiz(createQuizVariables).execute();
QuizConnector.instance.DeleteQuiz(deleteQuizVariables).execute();
QuizConnector.instance.CreateQuestion(createQuestionVariables).execute();
QuizConnector.instance.CreateQuizAttempt(createQuizAttemptVariables).execute();
QuizConnector.instance.CreateQuestionAttempt(createQuestionAttemptVariables).execute();
QuizConnector.instance.UpdateMyQuizUsernames(updateMyQuizUsernamesVariables).execute();
QuizConnector.instance.RateQuiz(rateQuizVariables).execute();
QuizConnector.instance.ListQuizzes().execute();
QuizConnector.instance.GetQuiz(getQuizVariables).execute();
QuizConnector.instance.GetMyRatingForQuiz(getMyRatingForQuizVariables).execute();

```

## Optional Fields

Some operations may have optional fields. In these cases, the Flutter SDK exposes a builder method, and will have to be set separately.

Optional fields can be discovered based on classes that have `Optional` object types.

This is an example of a mutation with an optional field:

```dart
await QuizConnector.instance.CreateQuiz({ ... })
.quizTime(...)
.execute();
```

Note: the above example is a mutation, but the same logic applies to query operations as well. Additionally, `createMovie` is an example, and may not be available to the user.

