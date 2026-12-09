class FixtureModel {
  final String id;
  final String tournament;
  final String stage;
  final String venue;
  final String dateDay;
  final int dateNumber;
  final String month;
  final String timeIST;
  final String team1;
  final String team1Code;
  final String team2;
  final String team2Code;
  final String status; // LIVE, TODAY, UPCOMING, RESULT
  final String? resultText;
  final String? countdown;
  final String headToHead;
  final bool hasReminder;

  const FixtureModel({
    required this.id,
    required this.tournament,
    required this.stage,
    required this.venue,
    required this.dateDay,
    required this.dateNumber,
    required this.month,
    required this.timeIST,
    required this.team1,
    required this.team1Code,
    required this.team2,
    required this.team2Code,
    required this.status,
    this.resultText,
    this.countdown,
    required this.headToHead,
    this.hasReminder = false,
  });

  FixtureModel copyWith({bool? hasReminder}) {
    return FixtureModel(
      id: id,
      tournament: tournament,
      stage: stage,
      venue: venue,
      dateDay: dateDay,
      dateNumber: dateNumber,
      month: month,
      timeIST: timeIST,
      team1: team1,
      team1Code: team1Code,
      team2: team2,
      team2Code: team2Code,
      status: status,
      resultText: resultText,
      countdown: countdown,
      headToHead: headToHead,
      hasReminder: hasReminder ?? this.hasReminder,
    );
  }
}
