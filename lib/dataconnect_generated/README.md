# dataconnect_generated SDK

## Installation
```sh
flutter pub get firebase_data_connect
flutterfire configure
```
For more information, see [Flutter for Firebase installation documentation](https://firebase.google.com/docs/data-connect/flutter-sdk#use-core).

## Data Connect instance
Each connector creates a static class, with an instance of the `DataConnect` class that can be used to connect to your Data Connect backend and call operations.

### Connecting to the emulator

```dart
String host = 'localhost'; // or your host name
int port = 9399; // or your port number
QuizConnector.instance.dataConnect.useDataConnectEmulator(host, port);
```

You can also call queries and mutations by using the connector class.
## Queries

### ListQuizzes
#### Required Arguments
```dart
// No required arguments
QuizConnector.instance.listQuizzes().execute();
```



#### Return Type
`execute()` returns a `QueryResult<ListQuizzesData, void>`
```dart
/// Result of an Operation Request (query/mutation).
class OperationResult<Data, Variables> {
  OperationResult(this.dataConnect, this.data, this.ref);
  Data data;
  OperationRef<Data, Variables> ref;
  FirebaseDataConnect dataConnect;
}

/// Result of a query request. Created to hold extra variables in the future.
class QueryResult<Data, Variables> extends OperationResult<Data, Variables> {
  QueryResult(super.dataConnect, super.data, super.ref);
}

final result = await QuizConnector.instance.listQuizzes();
ListQuizzesData data = result.data;
final ref = result.ref;
```

#### Getting the Ref
Each builder returns an `execute` function, which is a helper function that creates a `Ref` object, and executes the underlying operation.
An example of how to use the `Ref` object is shown below:
```dart
final ref = QuizConnector.instance.listQuizzes().ref();
ref.execute();

ref.subscribe(...);
```


### GetQuiz
#### Required Arguments
```dart
String id = ...;
QuizConnector.instance.getQuiz(
  id: id,
).execute();
```



#### Return Type
`execute()` returns a `QueryResult<GetQuizData, GetQuizVariables>`
```dart
/// Result of an Operation Request (query/mutation).
class OperationResult<Data, Variables> {
  OperationResult(this.dataConnect, this.data, this.ref);
  Data data;
  OperationRef<Data, Variables> ref;
  FirebaseDataConnect dataConnect;
}

/// Result of a query request. Created to hold extra variables in the future.
class QueryResult<Data, Variables> extends OperationResult<Data, Variables> {
  QueryResult(super.dataConnect, super.data, super.ref);
}

final result = await QuizConnector.instance.getQuiz(
  id: id,
);
GetQuizData data = result.data;
final ref = result.ref;
```

#### Getting the Ref
Each builder returns an `execute` function, which is a helper function that creates a `Ref` object, and executes the underlying operation.
An example of how to use the `Ref` object is shown below:
```dart
String id = ...;

final ref = QuizConnector.instance.getQuiz(
  id: id,
).ref();
ref.execute();

ref.subscribe(...);
```


### GetMyRatingForQuiz
#### Required Arguments
```dart
String quizId = ...;
QuizConnector.instance.getMyRatingForQuiz(
  quizId: quizId,
).execute();
```



#### Return Type
`execute()` returns a `QueryResult<GetMyRatingForQuizData, GetMyRatingForQuizVariables>`
```dart
/// Result of an Operation Request (query/mutation).
class OperationResult<Data, Variables> {
  OperationResult(this.dataConnect, this.data, this.ref);
  Data data;
  OperationRef<Data, Variables> ref;
  FirebaseDataConnect dataConnect;
}

/// Result of a query request. Created to hold extra variables in the future.
class QueryResult<Data, Variables> extends OperationResult<Data, Variables> {
  QueryResult(super.dataConnect, super.data, super.ref);
}

final result = await QuizConnector.instance.getMyRatingForQuiz(
  quizId: quizId,
);
GetMyRatingForQuizData data = result.data;
final ref = result.ref;
```

#### Getting the Ref
Each builder returns an `execute` function, which is a helper function that creates a `Ref` object, and executes the underlying operation.
An example of how to use the `Ref` object is shown below:
```dart
String quizId = ...;

final ref = QuizConnector.instance.getMyRatingForQuiz(
  quizId: quizId,
).ref();
ref.execute();

ref.subscribe(...);
```


### GetMyPublishedQuizzes
#### Required Arguments
```dart
// No required arguments
QuizConnector.instance.getMyPublishedQuizzes().execute();
```



#### Return Type
`execute()` returns a `QueryResult<GetMyPublishedQuizzesData, void>`
```dart
/// Result of an Operation Request (query/mutation).
class OperationResult<Data, Variables> {
  OperationResult(this.dataConnect, this.data, this.ref);
  Data data;
  OperationRef<Data, Variables> ref;
  FirebaseDataConnect dataConnect;
}

/// Result of a query request. Created to hold extra variables in the future.
class QueryResult<Data, Variables> extends OperationResult<Data, Variables> {
  QueryResult(super.dataConnect, super.data, super.ref);
}

final result = await QuizConnector.instance.getMyPublishedQuizzes();
GetMyPublishedQuizzesData data = result.data;
final ref = result.ref;
```

#### Getting the Ref
Each builder returns an `execute` function, which is a helper function that creates a `Ref` object, and executes the underlying operation.
An example of how to use the `Ref` object is shown below:
```dart
final ref = QuizConnector.instance.getMyPublishedQuizzes().ref();
ref.execute();

ref.subscribe(...);
```


### GetAttemptsForQuiz
#### Required Arguments
```dart
String quizId = ...;
QuizConnector.instance.getAttemptsForQuiz(
  quizId: quizId,
).execute();
```



#### Return Type
`execute()` returns a `QueryResult<GetAttemptsForQuizData, GetAttemptsForQuizVariables>`
```dart
/// Result of an Operation Request (query/mutation).
class OperationResult<Data, Variables> {
  OperationResult(this.dataConnect, this.data, this.ref);
  Data data;
  OperationRef<Data, Variables> ref;
  FirebaseDataConnect dataConnect;
}

/// Result of a query request. Created to hold extra variables in the future.
class QueryResult<Data, Variables> extends OperationResult<Data, Variables> {
  QueryResult(super.dataConnect, super.data, super.ref);
}

final result = await QuizConnector.instance.getAttemptsForQuiz(
  quizId: quizId,
);
GetAttemptsForQuizData data = result.data;
final ref = result.ref;
```

#### Getting the Ref
Each builder returns an `execute` function, which is a helper function that creates a `Ref` object, and executes the underlying operation.
An example of how to use the `Ref` object is shown below:
```dart
String quizId = ...;

final ref = QuizConnector.instance.getAttemptsForQuiz(
  quizId: quizId,
).ref();
ref.execute();

ref.subscribe(...);
```

## Mutations

### CreateQuiz
#### Required Arguments
```dart
String title = ...;
String description = ...;
String createdByUsername = ...;
QuizConnector.instance.createQuiz(
  title: title,
  description: description,
  createdByUsername: createdByUsername,
).execute();
```

#### Optional Arguments
We return a builder for each query. For CreateQuiz, we created `CreateQuizBuilder`. For queries and mutations with optional parameters, we return a builder class.
The builder pattern allows Data Connect to distinguish between fields that haven't been set and fields that have been set to null. A field can be set by calling its respective setter method like below:
```dart
class CreateQuizVariablesBuilder {
  ...
   CreateQuizVariablesBuilder quizTime(int? t) {
   _quizTime.value = t;
   return this;
  }

  ...
}
QuizConnector.instance.createQuiz(
  title: title,
  description: description,
  createdByUsername: createdByUsername,
)
.quizTime(quizTime)
.execute();
```

#### Return Type
`execute()` returns a `OperationResult<CreateQuizData, CreateQuizVariables>`
```dart
/// Result of an Operation Request (query/mutation).
class OperationResult<Data, Variables> {
  OperationResult(this.dataConnect, this.data, this.ref);
  Data data;
  OperationRef<Data, Variables> ref;
  FirebaseDataConnect dataConnect;
}

final result = await QuizConnector.instance.createQuiz(
  title: title,
  description: description,
  createdByUsername: createdByUsername,
);
CreateQuizData data = result.data;
final ref = result.ref;
```

#### Getting the Ref
Each builder returns an `execute` function, which is a helper function that creates a `Ref` object, and executes the underlying operation.
An example of how to use the `Ref` object is shown below:
```dart
String title = ...;
String description = ...;
String createdByUsername = ...;

final ref = QuizConnector.instance.createQuiz(
  title: title,
  description: description,
  createdByUsername: createdByUsername,
).ref();
ref.execute();
```


### DeleteQuiz
#### Required Arguments
```dart
String id = ...;
QuizConnector.instance.deleteQuiz(
  id: id,
).execute();
```



#### Return Type
`execute()` returns a `OperationResult<DeleteQuizData, DeleteQuizVariables>`
```dart
/// Result of an Operation Request (query/mutation).
class OperationResult<Data, Variables> {
  OperationResult(this.dataConnect, this.data, this.ref);
  Data data;
  OperationRef<Data, Variables> ref;
  FirebaseDataConnect dataConnect;
}

final result = await QuizConnector.instance.deleteQuiz(
  id: id,
);
DeleteQuizData data = result.data;
final ref = result.ref;
```

#### Getting the Ref
Each builder returns an `execute` function, which is a helper function that creates a `Ref` object, and executes the underlying operation.
An example of how to use the `Ref` object is shown below:
```dart
String id = ...;

final ref = QuizConnector.instance.deleteQuiz(
  id: id,
).ref();
ref.execute();
```


### CreateQuestion
#### Required Arguments
```dart
String quizId = ...;
String prompt = ...;
String rightAnswer = ...;
String wrongAnswers = ...;
QuizConnector.instance.createQuestion(
  quizId: quizId,
  prompt: prompt,
  rightAnswer: rightAnswer,
  wrongAnswers: wrongAnswers,
).execute();
```



#### Return Type
`execute()` returns a `OperationResult<CreateQuestionData, CreateQuestionVariables>`
```dart
/// Result of an Operation Request (query/mutation).
class OperationResult<Data, Variables> {
  OperationResult(this.dataConnect, this.data, this.ref);
  Data data;
  OperationRef<Data, Variables> ref;
  FirebaseDataConnect dataConnect;
}

final result = await QuizConnector.instance.createQuestion(
  quizId: quizId,
  prompt: prompt,
  rightAnswer: rightAnswer,
  wrongAnswers: wrongAnswers,
);
CreateQuestionData data = result.data;
final ref = result.ref;
```

#### Getting the Ref
Each builder returns an `execute` function, which is a helper function that creates a `Ref` object, and executes the underlying operation.
An example of how to use the `Ref` object is shown below:
```dart
String quizId = ...;
String prompt = ...;
String rightAnswer = ...;
String wrongAnswers = ...;

final ref = QuizConnector.instance.createQuestion(
  quizId: quizId,
  prompt: prompt,
  rightAnswer: rightAnswer,
  wrongAnswers: wrongAnswers,
).ref();
ref.execute();
```


### CreateQuizAttempt
#### Required Arguments
```dart
String quizId = ...;
Timestamp finishTime = ...;
int secondsToFinish = ...;
int numCorrect = ...;
int numTotal = ...;
QuizConnector.instance.createQuizAttempt(
  quizId: quizId,
  finishTime: finishTime,
  secondsToFinish: secondsToFinish,
  numCorrect: numCorrect,
  numTotal: numTotal,
).execute();
```



#### Return Type
`execute()` returns a `OperationResult<CreateQuizAttemptData, CreateQuizAttemptVariables>`
```dart
/// Result of an Operation Request (query/mutation).
class OperationResult<Data, Variables> {
  OperationResult(this.dataConnect, this.data, this.ref);
  Data data;
  OperationRef<Data, Variables> ref;
  FirebaseDataConnect dataConnect;
}

final result = await QuizConnector.instance.createQuizAttempt(
  quizId: quizId,
  finishTime: finishTime,
  secondsToFinish: secondsToFinish,
  numCorrect: numCorrect,
  numTotal: numTotal,
);
CreateQuizAttemptData data = result.data;
final ref = result.ref;
```

#### Getting the Ref
Each builder returns an `execute` function, which is a helper function that creates a `Ref` object, and executes the underlying operation.
An example of how to use the `Ref` object is shown below:
```dart
String quizId = ...;
Timestamp finishTime = ...;
int secondsToFinish = ...;
int numCorrect = ...;
int numTotal = ...;

final ref = QuizConnector.instance.createQuizAttempt(
  quizId: quizId,
  finishTime: finishTime,
  secondsToFinish: secondsToFinish,
  numCorrect: numCorrect,
  numTotal: numTotal,
).ref();
ref.execute();
```


### CreateQuestionAttempt
#### Required Arguments
```dart
String quizAttemptId = ...;
String prompt = ...;
bool correct = ...;
QuizConnector.instance.createQuestionAttempt(
  quizAttemptId: quizAttemptId,
  prompt: prompt,
  correct: correct,
).execute();
```



#### Return Type
`execute()` returns a `OperationResult<CreateQuestionAttemptData, CreateQuestionAttemptVariables>`
```dart
/// Result of an Operation Request (query/mutation).
class OperationResult<Data, Variables> {
  OperationResult(this.dataConnect, this.data, this.ref);
  Data data;
  OperationRef<Data, Variables> ref;
  FirebaseDataConnect dataConnect;
}

final result = await QuizConnector.instance.createQuestionAttempt(
  quizAttemptId: quizAttemptId,
  prompt: prompt,
  correct: correct,
);
CreateQuestionAttemptData data = result.data;
final ref = result.ref;
```

#### Getting the Ref
Each builder returns an `execute` function, which is a helper function that creates a `Ref` object, and executes the underlying operation.
An example of how to use the `Ref` object is shown below:
```dart
String quizAttemptId = ...;
String prompt = ...;
bool correct = ...;

final ref = QuizConnector.instance.createQuestionAttempt(
  quizAttemptId: quizAttemptId,
  prompt: prompt,
  correct: correct,
).ref();
ref.execute();
```


### UpdateMyQuizUsernames
#### Required Arguments
```dart
String username = ...;
QuizConnector.instance.updateMyQuizUsernames(
  username: username,
).execute();
```



#### Return Type
`execute()` returns a `OperationResult<UpdateMyQuizUsernamesData, UpdateMyQuizUsernamesVariables>`
```dart
/// Result of an Operation Request (query/mutation).
class OperationResult<Data, Variables> {
  OperationResult(this.dataConnect, this.data, this.ref);
  Data data;
  OperationRef<Data, Variables> ref;
  FirebaseDataConnect dataConnect;
}

final result = await QuizConnector.instance.updateMyQuizUsernames(
  username: username,
);
UpdateMyQuizUsernamesData data = result.data;
final ref = result.ref;
```

#### Getting the Ref
Each builder returns an `execute` function, which is a helper function that creates a `Ref` object, and executes the underlying operation.
An example of how to use the `Ref` object is shown below:
```dart
String username = ...;

final ref = QuizConnector.instance.updateMyQuizUsernames(
  username: username,
).ref();
ref.execute();
```


### RateQuiz
#### Required Arguments
```dart
String quizId = ...;
int rating = ...;
QuizConnector.instance.rateQuiz(
  quizId: quizId,
  rating: rating,
).execute();
```



#### Return Type
`execute()` returns a `OperationResult<RateQuizData, RateQuizVariables>`
```dart
/// Result of an Operation Request (query/mutation).
class OperationResult<Data, Variables> {
  OperationResult(this.dataConnect, this.data, this.ref);
  Data data;
  OperationRef<Data, Variables> ref;
  FirebaseDataConnect dataConnect;
}

final result = await QuizConnector.instance.rateQuiz(
  quizId: quizId,
  rating: rating,
);
RateQuizData data = result.data;
final ref = result.ref;
```

#### Getting the Ref
Each builder returns an `execute` function, which is a helper function that creates a `Ref` object, and executes the underlying operation.
An example of how to use the `Ref` object is shown below:
```dart
String quizId = ...;
int rating = ...;

final ref = QuizConnector.instance.rateQuiz(
  quizId: quizId,
  rating: rating,
).ref();
ref.execute();
```

