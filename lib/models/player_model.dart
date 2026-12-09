class PlayerModel {
  final int rank;
  final String name;
  final String shortName;
  final String team;
  final String role;
  final int innings;
  final String highScore;
  final int runs;
  final double average;
  final double strikeRate;
  final int fours;
  final int sixes;
  final double boundaryConversion;
  final String form;
  final String milestone;
  final double boundaryPct;
  final double dotBallsPct;
  final String avatarUrl;

  const PlayerModel({
    required this.rank,
    required this.name,
    required this.shortName,
    required this.team,
    required this.role,
    required this.innings,
    required this.highScore,
    required this.runs,
    required this.average,
    required this.strikeRate,
    required this.fours,
    required this.sixes,
    required this.boundaryConversion,
    required this.form,
    required this.milestone,
    required this.boundaryPct,
    required this.dotBallsPct,
    required this.avatarUrl,
  });
}

class ImpactRatingModel {
  final String name;
  final String team;
  final String tag;
  final double rating;
  final double percentage;

  const ImpactRatingModel({
    required this.name,
    required this.team,
    required this.tag,
    required this.rating,
    required this.percentage,
  });
}
