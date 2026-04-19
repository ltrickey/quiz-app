import 'package:quiz_app/question.dart';
import 'package:quiz_app/quiz.dart';

final sampleQuizzes = [

// final String prompt;
// final Map<int, String> answers;
// final int correctIdx;
  Quiz(
    'Other Quiz',
    'Lorem ipsum dolor sit amet, t aliquip ex ea commodo consequat. Duis aute irure dolor in ulla pariatur.',
    [
      Question(
          "What is my favorite color?",
          const {1: 'red',
            2: 'blue',
            3: 'green',
            4: 'yellow'},
          3
      ),
      Question(
          "What time is it?",
          const {1: '10am',
            2: '8:33pm',
            3: '12am',
            4: 'I am not awake yet'},
          2
      ),

    ],
  ),
  Quiz(
    'First Quiz',
    'Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt ut labore et dolore magna aliqua. Ut enim ad minim veniam, quis nostrud exercitation ullamco laboris nisi ut aliquip ex ea commodo consequat. Duis aute irure dolor in reprehenderit in voluptate velit esse cillum dolore eu fugiat nulla pariatur. Excepteur sint occaecat cupidatat non proident, sunt in culpa qui officia deserunt mollit anim id est laborum.',
    [
      Question(
        "What is my favorite color?",
        const {1: 'red',
        2: 'blue',
        3: 'green',
        4: 'yellow'},
        3
      ),
      Question(
          "What time is it?",
          const {1: '10am',
            2: '8:33pm',
            3: '12am',
            4: 'I am not awake yet'},
          2
      ),
    ],
  ),
];
