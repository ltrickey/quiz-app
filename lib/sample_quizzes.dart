import 'package:quiz_app/data/question.dart';
import 'package:quiz_app/data/quiz.dart';

final sampleQuizzes = [

// final String prompt;
// final Map<int, String> answers;
// final int correctIdx;
  Quiz(
    'Other Quiz',
    'This is another quiz I made',
    [
      Question(
          "Who put the bop in the bop-she-bop-she-bop?",
          const ['Who was that man?',
            'Id like to shake his hand',
            'he made my baby fall in love with me',
            ],
          'gross',
      ),
      Question(
          "What time is it?",
          ['10am',
            '8:33pm',
            '12am',
            ],
          'I am not awake yet',
      ),
      Question(
        "How Now Brown Cow",
        ['Oat',
          'skim',
          'whole',
        ],
        'chocolate',
      ),
      Question(
        "Who's problem?",
        const ['Yours',
          'Mine',
          'His',
        ],
        'Ours',
      ),

    ],
  ),
  Quiz(
    'First Quiz',
    'This is my first quiz.',
    [
      Question(
        "What is my favorite color?",
        const ['red',
        'blue',
        'green',
        ],
          'yellow',

      ),
      Question(
          "What time is it?",
          const ['10am',
            '8:33pm',
            '12am'
          ],
          'Go back to sleep',

      ),
    ],
  ),
];
