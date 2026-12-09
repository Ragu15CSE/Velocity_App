enum QualificationStatus {
  qualified,
  contention,
  eliminated,
}

class StandingModel {
  final int rank;
  final String teamName;
  final String teamCode;
  final int played;
  final int won;
  final int lost;
  final int tied;
  final int noResult;
  final String netRunRate;
  final int points;
  final List<String> form; // e.g. ["W", "W", "L", "W", "W"]
  final QualificationStatus status;
  final String nextMatch;

  const StandingModel({
    required this.rank,
    required this.teamName,
    required this.teamCode,
    required this.played,
    required this.won,
    required this.lost,
    this.tied = 0,
    this.noResult = 0,
    required this.netRunRate,
    required this.points,
    required this.form,
    required this.status,
    required this.nextMatch,
  });
}
