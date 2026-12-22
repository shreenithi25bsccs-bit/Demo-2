class QuizOption {
  const QuizOption(this.id, this.label, this.emoji, [this.hint = '']);

  final String id;
  final String label;
  final String emoji;
  final String hint;
}

class QuizQuestion {
  const QuizQuestion({
    required this.id,
    required this.prompt,
    required this.subtitle,
    required this.options,
    this.multiSelect = false,
  });

  final String id;
  final String prompt;
  final String subtitle;
  final List<QuizOption> options;
  final bool multiSelect;
}

/// Ten short questions designed to take about 2 minutes.
const List<QuizQuestion> quizQuestions = [
  QuizQuestion(
    id: 'starting_mood',
    prompt: 'How are you feeling lately?',
    subtitle: 'There is no wrong answer — this just helps us pick a gentle starting point.',
    options: [
      QuizOption('bored', 'Bored', '😕', 'Want something to do'),
      QuizOption('stuck', 'Stuck', '🌫️', 'Want a fresh spark'),
      QuizOption('curious', 'Curious', '✨', 'Keen to try something new'),
      QuizOption('burned_out', 'Low / burned out', '🫧', 'Need something easy'),
    ],
  ),
  QuizQuestion(
    id: 'energy',
    prompt: 'How much energy do you have right now?',
    subtitle: 'Pick the version of you that shows up on an ordinary day.',
    options: [
      QuizOption('low', 'Not much', '🪴', 'Quiet and seated'),
      QuizOption('gentle', 'A little', '☕', 'Light movement okay'),
      QuizOption('active', 'Plenty', '🌤️', 'Happy to move around'),
    ],
  ),
  QuizQuestion(
    id: 'minutes',
    prompt: 'How much time can you give it per day?',
    subtitle: 'Every hobby starts with a 7-day challenge sized for real life.',
    options: [
      QuizOption('10', 'About 10 minutes', '⏱️'),
      QuizOption('20', 'About 20 minutes', '⏳'),
      QuizOption('30', '30 minutes or more', '🕰️'),
    ],
  ),
  QuizQuestion(
    id: 'budget',
    prompt: 'What would you rather spend on supplies?',
    subtitle: 'Every suggestion includes a cheap starter list.',
    options: [
      QuizOption('free', 'Nothing right now', '🆓', 'Use what I have'),
      QuizOption('under10', 'Under \$10', '🪙'),
      QuizOption('under20', 'Up to \$20', '💸'),
    ],
  ),
  QuizQuestion(
    id: 'setting',
    prompt: 'Where would you rather be?',
    subtitle: 'Think about where you feel most comfortable.',
    options: [
      QuizOption('indoor', 'Inside', '🏠'),
      QuizOption('outdoor', 'Outside', '🌳'),
      QuizOption('both', 'Either is fine', '🪟'),
    ],
  ),
  QuizQuestion(
    id: 'sociality',
    prompt: 'Solo time or shared time?',
    subtitle: 'Some hobbies recharge alone; others are better together.',
    options: [
      QuizOption('solo', 'On my own', '🎧'),
      QuizOption('social', 'With other people', '🫶'),
      QuizOption('either', 'Either works', '🤝'),
    ],
  ),
  QuizQuestion(
    id: 'styles',
    prompt: 'What sounds appealing?',
    subtitle: 'Choose as many as you like.',
    multiSelect: true,
    options: [
      QuizOption('creative', 'Making things', '🎨'),
      QuizOption('calm', 'Quiet & calming', '🍃'),
      QuizOption('nature', 'Being around nature', '🐦'),
      QuizOption('physical', 'Moving my body', '🧘'),
      QuizOption('social', 'Playing & connecting', '🎲'),
      QuizOption('curious', 'Learning & puzzles', '🧩'),
    ],
  ),
  QuizQuestion(
    id: 'vibe',
    prompt: 'Pick a vibe for your first week',
    subtitle: 'How do you want these 10–20 minutes to feel?',
    options: [
      QuizOption('quiet', 'Quiet and mindful', '🫧'),
      QuizOption('playful', 'Light and playful', '🎉'),
      QuizOption('hands_on', 'Hands-on and practical', '🪡'),
    ],
  ),
  QuizQuestion(
    id: 'dislikes',
    prompt: 'Anything you would rather avoid?',
    subtitle: 'Optional — choose any that apply.',
    multiSelect: true,
    options: [
      QuizOption('social', 'Being social', '🙈'),
      QuizOption('outdoor', 'Going outside', '🌧️'),
      QuizOption('spending', 'Spending money', '🪙'),
      QuizOption('sweaty', 'Getting sweaty', '💦'),
      QuizOption('mess', 'Making a mess', '🧽'),
    ],
  ),
  QuizQuestion(
    id: 'reward',
    prompt: 'What would feel best after a session?',
    subtitle: 'Last one — then we will suggest three hobbies.',
    options: [
      QuizOption('object', 'A small finished thing', '🖼️'),
      QuizOption('calmer', 'Feeling calmer', '🌿'),
      QuizOption('skill', 'Learning a little', '📚'),
      QuizOption('sharing', 'Sharing it with someone', '💌'),
    ],
  ),
];

/// Extra styles contributed by the vibe and reward questions.
const Map<String, List<String>> styleBoosts = {
  'quiet': ['calm', 'mindful'],
  'playful': ['playful', 'social'],
  'hands_on': ['building', 'creative'],
  'object': ['creative', 'building'],
  'calmer': ['calm', 'mindful'],
  'skill': ['curious'],
  'sharing': ['social'],
};
