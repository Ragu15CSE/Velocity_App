class CommentaryItem {
  final String id;
  final String ball;
  final String outcome;
  final String headline;
  final String narrative;
  final bool isWicket;
  final bool isBoundary;
  final String? distance;
  final String? speed;
  final String? exitVelo;
  final String? badgeText;
  final String? dismissalDetails;
  final String? dismissalStats;
  final bool isOverBreak;
  final String? overSummary;
  final int? runs;
  final String? striker;
  final String? bowler;
  final String? timestamp;
  final String? overNumber;
  final int? ballNumber;

  const CommentaryItem({
    String? id,
    String? ball,
    required this.outcome,
    String? headline,
    required this.narrative,
    this.isWicket = false,
    this.isBoundary = false,
    this.distance,
    this.speed,
    this.exitVelo,
    this.badgeText,
    this.dismissalDetails,
    this.dismissalStats,
    this.isOverBreak = false,
    this.overSummary,
    this.runs,
    this.striker,
    this.bowler,
    this.timestamp,
    this.overNumber,
    this.ballNumber,
  })  : id = id ?? ball ?? '',
        ball = ball ?? id ?? '',
        headline = headline ?? '';
}

typedef CommentaryModel = CommentaryItem;

