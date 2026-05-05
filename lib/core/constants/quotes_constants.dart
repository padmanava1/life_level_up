abstract final class QuotesConstants {
  static const List<String> quotes = [
    'Hit protein every meal — hair, muscle, and energy all depend on it.',
    'Walk 10 min after lunch. That one habit flattens belly faster than any diet.',
    'You don\'t need extreme fasting. Eat smart, not less.',
    'Desk job = tight hip flexors. 2 min stretch every 45 min changes everything.',
    '8,000 steps a day melts more belly fat than 1 hour of gym once a week.',
    'Sleep same time every night. That\'s not a lifestyle tip — it\'s fat loss science.',
    'Protein + strength training = the only reliable way to fix skinny-fat.',
    '3 litres of water in Ahmedabad heat isn\'t optional. It\'s survival.',
    'Light dinner is not punishment. It\'s the hack for next-day energy.',
    'Postural fix: screen at eye level, feet flat, core lightly braced. Do it now.',
    'The study hours you log today are the salary jump you get in 6 months.',
    'Consistency beats perfection. Show up 80% good for 90 days straight.',
    'Belly fat is stubborn but not bulletproof. Protein + walks + sleep = results.',
    'Don\'t skip dinner. Fix what\'s in it.',
    'Every 45 minutes at your desk: stand, walk, stretch. This alone helps.',
    'You are not overweight — you\'re under-muscled. Train accordingly.',
    'Whey, curd, eggs, fish: the four pillars of hair, bone, and muscle repair.',
    'Glute bridges and planks fix pelvic tilt. Do them daily.',
    '4 hours of deep study daily is more career ROI than any certification.',
    'Chaas + watermelon + lemon water = your Ahmedabad summer survival stack.',
    'The belly you want is 3–5 kg away. Not 20. Perspective matters.',
    'No phone 20 min before bed. Your sleep quality doubles. Try it tonight.',
    'A 30-min brisk walk after work burns more than you think — and reduces cortisol.',
    'Sunlight for 15 min every morning = free Vitamin D and better mood.',
    'Almonds, flaxseed, eggs — eat these daily. Hair doesn\'t grow from stress alone.',
    'If you\'re hungry at night: curd, eggs, fruit. Not chips, not Maggi.',
    'Progress photo at Day 30 will motivate you more than any quote.',
    'Cook simple. Eat protein. Walk daily. That\'s 80% of the work.',
    'Discipline in small things compounds. The dish done at night = better morning.',
    'You\'re a software engineer levelling up — body and career at the same time.',
  ];

  static String quoteForDay(DateTime date) {
    return quotes[date.day % quotes.length];
  }
}
