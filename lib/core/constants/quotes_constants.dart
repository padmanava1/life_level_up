abstract final class QuotesConstants {
  static const List<String> quotes = [
    'Consistency beats intensity. Show up every day.',
    'Your future self is watching. Make them proud.',
    'Small daily improvements lead to stunning results.',
    'The secret of your future is hidden in your daily routine.',
    'Success is the sum of small efforts repeated day in and day out.',
    'Do something today that your future self will thank you for.',
    'You don\'t rise to the level of your goals. You fall to the level of your systems.',
    'Motivation gets you started. Habit keeps you going.',
    'Every day you miss playing is a day you get better.',
    'Build today so you can enjoy tomorrow.',
    'The only bad workout is the one that didn\'t happen.',
    'Discipline is choosing what you want most over what you want now.',
    'One percent better every day is 37x better in a year.',
    'Your habits are your identity. Choose wisely.',
    'The pain of discipline is far less than the pain of regret.',
    'Champions train, losers complain.',
    'Eat right. Train hard. Think positive. Sleep well. Repeat.',
    'Take care of your body. It\'s the only place you have to live.',
    'Study hard. Work smart. Live well.',
    'You are what you repeatedly do.',
    'The difference between who you are and who you want to be is what you do.',
    'Energy flows where attention goes.',
    'Excellence is not a destination, it\'s a continuous journey.',
    'Fall seven times. Stand up eight.',
    'Push yourself because no one else is going to do it for you.',
    'Dream it. Wish it. Do it.',
    'Little by little, a little becomes a lot.',
    'The harder you work, the luckier you get.',
    'Believe you can and you\'re halfway there.',
    'Make today count. Future you is watching.',
  ];

  static String quoteForDay(DateTime date) {
    return quotes[date.day % quotes.length];
  }
}
