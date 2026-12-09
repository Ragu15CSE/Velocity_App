class MatchModel {
  final String id;
  final String tournament;
  final String stage;
  final String venue;
  final String status; // LIVE, RESULT, UPCOMING
  final String team1;
  final String team1Code;
  final String team1Score;
  final String team1Overs;
  final bool team1IsBatting;
  final String team2;
  final String team2Code;
  final String team2Score;
  final String team2Overs;
  final bool team2IsBatting;
  final String equation;
  final String? target;
  final double crr;
  final double? rrr;
  final double winProbTeam1;
  final double winProbTeam2;
  final BatterModel striker;
  final BatterModel nonStriker;
  final BowlerModel bowler;
  final List<String> currentOverBalls;
  final List<String> prevOverBalls;
  final String? resultNote;
  final String? startTime;

  const MatchModel({
    required this.id,
    required this.tournament,
    required this.stage,
    required this.venue,
    required this.status,
    required this.team1,
    required this.team1Code,
    required this.team1Score,
    required this.team1Overs,
    this.team1IsBatting = false,
    required this.team2,
    required this.team2Code,
    required this.team2Score,
    required this.team2Overs,
    this.team2IsBatting = false,
    required this.equation,
    this.target,
    required this.crr,
    this.rrr,
    required this.winProbTeam1,
    required this.winProbTeam2,
    required this.striker,
    required this.nonStriker,
    required this.bowler,
    required this.currentOverBalls,
    required this.prevOverBalls,
    this.resultNote,
    this.startTime,
  });

  MatchModel copyWith({
    String? id,
    String? tournament,
    String? stage,
    String? venue,
    String? status,
    String? team1,
    String? team1Code,
    String? team1Score,
    String? team1Overs,
    bool? team1IsBatting,
    String? team2,
    String? team2Code,
    String? team2Score,
    String? team2Overs,
    bool? team2IsBatting,
    String? equation,
    String? target,
    double? crr,
    double? rrr,
    double? winProbTeam1,
    double? winProbTeam2,
    BatterModel? striker,
    BatterModel? nonStriker,
    BowlerModel? bowler,
    List<String>? currentOverBalls,
    List<String>? prevOverBalls,
    String? resultNote,
    String? startTime,
  }) {
    return MatchModel(
      id: id ?? this.id,
      tournament: tournament ?? this.tournament,
      stage: stage ?? this.stage,
      venue: venue ?? this.venue,
      status: status ?? this.status,
      team1: team1 ?? this.team1,
      team1Code: team1Code ?? this.team1Code,
      team1Score: team1Score ?? this.team1Score,
      team1Overs: team1Overs ?? this.team1Overs,
      team1IsBatting: team1IsBatting ?? this.team1IsBatting,
      team2: team2 ?? this.team2,
      team2Code: team2Code ?? this.team2Code,
      team2Score: team2Score ?? this.team2Score,
      team2Overs: team2Overs ?? this.team2Overs,
      team2IsBatting: team2IsBatting ?? this.team2IsBatting,
      equation: equation ?? this.equation,
      target: target ?? this.target,
      crr: crr ?? this.crr,
      rrr: rrr ?? this.rrr,
      winProbTeam1: winProbTeam1 ?? this.winProbTeam1,
      winProbTeam2: winProbTeam2 ?? this.winProbTeam2,
      striker: striker ?? this.striker,
      nonStriker: nonStriker ?? this.nonStriker,
      bowler: bowler ?? this.bowler,
      currentOverBalls: currentOverBalls ?? this.currentOverBalls,
      prevOverBalls: prevOverBalls ?? this.prevOverBalls,
      resultNote: resultNote ?? this.resultNote,
      startTime: startTime ?? this.startTime,
    );
  }
}

class BatterModel {
  final String name;
  final int runs;
  final int balls;
  final int fours;
  final int sixes;
  final double strikeRate;
  final bool isOnStrike;

  const BatterModel({
    required this.name,
    required this.runs,
    required this.balls,
    required this.fours,
    required this.sixes,
    required this.strikeRate,
    this.isOnStrike = false,
  });
}

class BowlerModel {
  final String name;
  final String overs;
  final int maidens;
  final int runs;
  final int wickets;
  final double economy;

  const BowlerModel({
    required this.name,
    required this.overs,
    required this.maidens,
    required this.runs,
    required this.wickets,
    required this.economy,
  });
}
