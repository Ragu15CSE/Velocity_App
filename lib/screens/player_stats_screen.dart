import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../models/player_model.dart';
import '../data/mock_cricket_data.dart';

class PlayerStatsScreen extends StatefulWidget {
  const PlayerStatsScreen({super.key});

  @override
  State<PlayerStatsScreen> createState() => _PlayerStatsScreenState();
}

class _PlayerStatsScreenState extends State<PlayerStatsScreen> {
  final TextEditingController _searchController = TextEditingController();
  int _selectedTeamIndex = 0;
  final List<String> _teams = [
    'ALL TEAMS',
    'IND',
    'AUS',
    'SA',
    'WI',
    'ENG',
    'PAK',
  ];

  int _selectedCategoryIndex = 0;
  final List<String> _categories = [
    'Most Runs (Orange)',
    'Wickets (Purple)',
    'Highest SR',
    'MVP Points',
    'Most Sixes',
  ];

  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filteredBatsmen = MockCricketData.topBatsmen.where((p) {
      if (_selectedTeamIndex != 0) {
        if (p.team != _teams[_selectedTeamIndex]) return false;
      }
      if (_searchQuery.isNotEmpty) {
        final q = _searchQuery.toLowerCase();
        return p.name.toLowerCase().contains(q) ||
            p.team.toLowerCase().contains(q) ||
            p.role.toLowerCase().contains(q);
      }
      return true;
    }).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 90, 16, 110),
      children: [
        // Search Input Box
        _buildSearchBar(),
        const SizedBox(height: 12),

        // Team Selector Pills
        _buildTeamSelectorPills(),
        const SizedBox(height: 12),

        // Category Pills
        _buildCategoryPills(),
        const SizedBox(height: 16),

        // Featured Player Spotlight (Virat Kohli)
        _buildPlayerSpotlight(MockCricketData.topBatsmen.first),
        const SizedBox(height: 18),

        // Tournament Leaderboard Section
        _buildLeaderboardSection(filteredBatsmen),
        const SizedBox(height: 20),

        // Smart Stats Analytics: Boundary vs Dot Balls
        _buildEfficiencyAnalytics(),
        const SizedBox(height: 16),

        // Impact Index Rating
        _buildImpactIndexSection(),
        const SizedBox(height: 16),

        // Death Over Acceleration Zone (Overs 16-20)
        _buildAccelerationZone(),
      ],
    );
  }

  Widget _buildSearchBar() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.outlineVariant.withValues(alpha: 0.25)),
      ),
      child: TextField(
        controller: _searchController,
        style: AppTypography.bodyMd(color: AppColors.primary),
        onChanged: (val) => setState(() => _searchQuery = val),
        decoration: InputDecoration(
          hintText: 'Search player, team, or metric...',
          hintStyle: AppTypography.bodyMd(color: AppColors.outline),
          prefixIcon: const Icon(Icons.search_rounded, size: 20, color: AppColors.outline),
          suffixIcon: IconButton(
            icon: const Icon(Icons.tune_rounded, size: 20, color: AppColors.outline),
            onPressed: () {},
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        ),
      ),
    );
  }

  Widget _buildTeamSelectorPills() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: AppColors.surfaceContainerLowest.withValues(alpha: 0.9),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.outlineVariant.withValues(alpha: 0.2)),
        ),
        child: Row(
          children: List.generate(_teams.length, (index) {
            final isSelected = _selectedTeamIndex == index;
            return GestureDetector(
              onTap: () => setState(() => _selectedTeamIndex = index),
              child: Container(
                margin: const EdgeInsets.only(right: 4),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.primaryContainer : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: AppColors.primaryContainer.withValues(alpha: 0.3),
                            blurRadius: 8,
                          ),
                        ]
                      : null,
                ),
                child: Text(
                  _teams[index],
                  style: AppTypography.labelSm(
                    color: isSelected ? AppColors.onPrimaryContainer : AppColors.onSurfaceVariant,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }

  Widget _buildCategoryPills() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: List.generate(_categories.length, (index) {
          final isSelected = _selectedCategoryIndex == index;
          return GestureDetector(
            onTap: () => setState(() => _selectedCategoryIndex = index),
            child: Container(
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.surfaceContainerHigh : AppColors.surfaceContainer,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: isSelected ? AppColors.primaryContainer.withValues(alpha: 0.4) : Colors.transparent,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    index == 0
                        ? Icons.military_tech_rounded
                        : index == 1
                            ? Icons.sports_baseball_rounded
                            : index == 2
                                ? Icons.bolt_rounded
                                : Icons.hotel_class_rounded,
                    size: 16,
                    color: isSelected ? AppColors.primaryContainer : AppColors.onSurfaceVariant,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    _categories[index],
                    style: AppTypography.labelMd(
                      color: isSelected ? AppColors.primaryContainer : AppColors.onSurfaceVariant,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildPlayerSpotlight(PlayerModel player) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainer,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primaryContainer.withValues(alpha: 0.2)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: 16,
          ),
          BoxShadow(
            color: AppColors.primaryContainer.withValues(alpha: 0.06),
            blurRadius: 20,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Spotlight Header Badges
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.primaryContainer,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.local_fire_department_rounded, size: 14, color: AppColors.onPrimaryContainer),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          'TOURNAMENT TOP RUN-SCORER',
                          style: AppTypography.labelSm(
                            color: AppColors.onPrimaryContainer,
                            fontWeight: FontWeight.w800,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  'FORM: ${player.form}',
                  style: AppTypography.labelSm(color: AppColors.secondary, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Player Avatar + Name + Big Runs Display
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Stack(
                      children: [
                        Container(
                          width: 58,
                          height: 58,
                          decoration: BoxDecoration(
                            color: AppColors.surfaceContainerHigh,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppColors.primaryContainer.withValues(alpha: 0.3)),
                          ),
                          child: const Icon(
                            Icons.person,
                            size: 38,
                            color: AppColors.primaryContainer,
                          ),
                        ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                            decoration: const BoxDecoration(
                              color: AppColors.primaryContainer,
                              borderRadius: BorderRadius.only(topLeft: Radius.circular(6), bottomRight: Radius.circular(14)),
                            ),
                            child: Text(
                              '#1',
                              style: AppTypography.labelSm(color: AppColors.onPrimaryContainer, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  player.name,
                                  style: AppTypography.headlineMd(color: AppColors.primary, fontSize: 18),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                                decoration: BoxDecoration(
                                  color: AppColors.surfaceContainerHighest,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(player.team, style: AppTypography.labelSm(color: AppColors.onSurface)),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text('${player.innings} Innings • High Score: ${player.highScore}', style: AppTypography.bodySm(color: AppColors.onSurfaceVariant)),
                          const SizedBox(height: 4),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.baseline,
                            textBaseline: TextBaseline.alphabetic,
                            children: [
                              Text('${player.runs}', style: AppTypography.scoreDisplay(color: AppColors.primaryContainer, fontSize: 26)),
                              const SizedBox(width: 4),
                              Text('RUNS', style: AppTypography.labelSm(color: AppColors.onSurfaceVariant)),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),

              // Circular Gauge: 92% Boundary Conversion
              Column(
                children: [
                  SizedBox(
                    width: 52,
                    height: 52,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        CircularProgressIndicator(
                          value: player.boundaryConversion / 100,
                          backgroundColor: AppColors.surfaceContainerHigh,
                          valueColor: const AlwaysStoppedAnimation(AppColors.primaryContainer),
                          strokeWidth: 4,
                        ),
                        Text(
                          '${player.boundaryConversion.toInt()}%',
                          style: AppTypography.labelMd(color: AppColors.primary, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text('BOUNDARY CONV.', style: AppTypography.labelSm(color: AppColors.onSurfaceVariant, fontSize: 8)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),

          // 4-Column Stat Matrix
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatCell('AVERAGE', '${player.average}'),
                _buildStatCell('STRIKE RATE', '${player.strikeRate}', valueColor: AppColors.secondary),
                _buildStatCell('FOURS (4s)', '${player.fours}'),
                _buildStatCell('SIXES (6s)', '${player.sixes}', valueColor: AppColors.primaryContainer),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Milestones Composition
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  'MILESTONES COMPOSITION',
                  style: AppTypography.labelSm(color: AppColors.onSurfaceVariant),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  player.milestone,
                  style: AppTypography.labelSm(color: AppColors.primary, fontWeight: FontWeight.bold),
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.end,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: SizedBox(
              height: 6,
              child: Row(
                children: [
                  Expanded(flex: 25, child: Container(color: AppColors.secondary)),
                  const SizedBox(width: 2),
                  Expanded(flex: 40, child: Container(color: AppColors.primaryContainer)),
                  const SizedBox(width: 2),
                  Expanded(flex: 35, child: Container(color: AppColors.surfaceBright)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCell(String title, String value, {Color? valueColor}) {
    return Column(
      children: [
        Text(title, style: AppTypography.labelSm(color: AppColors.outline, fontSize: 9)),
        const SizedBox(height: 2),
        Text(
          value,
          style: AppTypography.headlineMd(color: valueColor ?? AppColors.onSurface, fontSize: 16),
        ),
      ],
    );
  }

  Widget _buildLeaderboardSection(List<PlayerModel> players) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Row(
                children: [
                  Flexible(
                    child: Text(
                      'Tournament Leaderboard',
                      style: AppTypography.headlineMd(color: AppColors.primary, fontSize: 16),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.secondary.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text('ACTIVE', style: AppTypography.labelSm(color: AppColors.secondary, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text('TOP 5 BATSMEN', style: AppTypography.labelSm(color: AppColors.outline)),
          ],
        ),
        const SizedBox(height: 8),

        // Table Micro-Bar Header
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          child: Row(
            children: [
              Expanded(flex: 1, child: Text('RK', style: AppTypography.labelSm(color: AppColors.outline))),
              Expanded(flex: 5, child: Text('BATSMAN', style: AppTypography.labelSm(color: AppColors.outline))),
              Expanded(flex: 2, child: Text('RUNS', textAlign: TextAlign.right, style: AppTypography.labelSm(color: AppColors.outline))),
              Expanded(flex: 2, child: Text('AVG', textAlign: TextAlign.right, style: AppTypography.labelSm(color: AppColors.outline))),
              Expanded(flex: 2, child: Text('SR', textAlign: TextAlign.right, style: AppTypography.labelSm(color: AppColors.outline))),
            ],
          ),
        ),
        const SizedBox(height: 4),

        // Leaderboard Rows
        ...players.map((p) {
          final isFirst = p.rank == 1;
          return Container(
            margin: const EdgeInsets.only(bottom: 6),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainer,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isFirst ? AppColors.primaryContainer.withValues(alpha: 0.3) : AppColors.outlineVariant.withValues(alpha: 0.12),
              ),
            ),
            child: Row(
              children: [
                // Rank
                Expanded(
                  flex: 1,
                  child: Container(
                    width: 20,
                    height: 20,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: isFirst ? AppColors.primaryContainer : AppColors.surfaceContainerHigh,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      '${p.rank}',
                      style: AppTypography.labelSm(
                        color: isFirst ? AppColors.onPrimaryContainer : AppColors.onSurface,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),

                // Player Info
                Expanded(
                  flex: 5,
                  child: Row(
                    children: [
                      const CircleAvatar(
                        radius: 12,
                        backgroundColor: AppColors.surfaceContainerHighest,
                        child: Icon(Icons.person, size: 14, color: AppColors.primaryContainer),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    p.shortName,
                                    style: AppTypography.labelMd(color: AppColors.primary, fontWeight: FontWeight.bold),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Text(p.team, style: AppTypography.labelSm(color: AppColors.onSurfaceVariant, fontSize: 9)),
                              ],
                            ),
                            Text(
                              '${p.innings} inns • HS: ${p.highScore}',
                              style: AppTypography.bodySm(color: AppColors.outline, fontSize: 10),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // Numbers
                Expanded(
                  flex: 2,
                  child: Text(
                    '${p.runs}',
                    textAlign: TextAlign.right,
                    style: AppTypography.headlineMd(
                      color: isFirst ? AppColors.primaryContainer : AppColors.primary,
                      fontSize: 15,
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    '${p.average}',
                    textAlign: TextAlign.right,
                    style: AppTypography.labelMd(color: AppColors.onSurface),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    '${p.strikeRate}',
                    textAlign: TextAlign.right,
                    style: AppTypography.labelMd(color: AppColors.secondary, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _buildEfficiencyAnalytics() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainer,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.outlineVariant.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'Efficiency: Boundary vs Dot Balls',
                  style: AppTypography.labelMd(color: AppColors.primary, fontWeight: FontWeight.bold),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Text('Tourn Avg: 41% Dots', style: AppTypography.labelSm(color: AppColors.onSurfaceVariant)),
            ],
          ),
          const SizedBox(height: 12),
          _buildEfficiencyRow('V. Kohli (IND)', 24.2, 47.4, 28.4),
          const SizedBox(height: 8),
          _buildEfficiencyRow('T. Head (AUS)', 29.1, 36.3, 34.6),
          const SizedBox(height: 8),
          _buildEfficiencyRow('N. Pooran (WI)', 31.8, 29.1, 39.1),
          const SizedBox(height: 10),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 12,
            runSpacing: 4,
            children: [
              _buildDot(AppColors.secondary, 'Boundaries (4s/6s)'),
              _buildDot(AppColors.primaryContainer.withValues(alpha: 0.6), 'Running Runs'),
              _buildDot(AppColors.surfaceBright, 'Dot Balls'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEfficiencyRow(String name, double boundary, double running, double dots) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                name,
                style: AppTypography.labelSm(color: AppColors.primary),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              '${boundary.toStringAsFixed(1)}% Bound • ${dots.toStringAsFixed(1)}% Dots',
              style: AppTypography.labelSm(color: AppColors.onSurfaceVariant, fontSize: 10),
            ),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(99),
          child: SizedBox(
            height: 6,
            child: Row(
              children: [
                Expanded(flex: boundary.toInt(), child: Container(color: AppColors.secondary)),
                const SizedBox(width: 1),
                Expanded(flex: running.toInt(), child: Container(color: AppColors.primaryContainer.withValues(alpha: 0.6))),
                const SizedBox(width: 1),
                Expanded(flex: dots.toInt(), child: Container(color: AppColors.surfaceBright)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDot(Color color, String label) {
    return Row(
      children: [
        Container(width: 7, height: 7, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 4),
        Text(label, style: AppTypography.labelSm(color: AppColors.onSurfaceVariant, fontSize: 9)),
      ],
    );
  }

  Widget _buildImpactIndexSection() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainer,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.outlineVariant.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.equalizer_rounded, size: 18, color: AppColors.secondary),
                  const SizedBox(width: 6),
                  Text('Impact Index Rating', style: AppTypography.labelMd(color: AppColors.primary, fontWeight: FontWeight.bold)),
                ],
              ),
              Text('WEIGHTED PRESSURE SR', style: AppTypography.labelSm(color: AppColors.outline)),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: MockCricketData.impactRatings.map((item) {
              return Expanded(
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Column(
                    children: [
                      Text('${item.rating}', style: AppTypography.scoreDisplay(color: AppColors.primaryContainer, fontSize: 18)),
                      const SizedBox(height: 2),
                      Text(item.name, style: AppTypography.labelMd(color: AppColors.primary, fontWeight: FontWeight.bold), overflow: TextOverflow.ellipsis),
                      Text(item.tag, style: AppTypography.labelSm(color: AppColors.secondary, fontSize: 9)),
                      const SizedBox(height: 6),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(99),
                        child: Container(
                          height: 4,
                          color: AppColors.surfaceContainerLowest,
                          child: FractionallySizedBox(
                            alignment: Alignment.centerLeft,
                            widthFactor: item.percentage,
                            child: Container(color: AppColors.primaryContainer),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildAccelerationZone() {
    final overs = [
      {'ov': 'OV 16', 'crr': '9.4', 'isPeak': false},
      {'ov': 'OV 17', 'crr': '10.8', 'isPeak': false},
      {'ov': 'OV 18', 'crr': '12.1', 'isPeak': false},
      {'ov': 'OV 19', 'crr': '13.6', 'isPeak': true},
      {'ov': 'OV 20', 'crr': '12.9', 'isPeak': false},
    ];

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.speed_rounded, size: 18, color: AppColors.primaryContainer),
                  const SizedBox(width: 6),
                  Text('Tournament Run Acceleration Zone', style: AppTypography.labelMd(color: AppColors.primary, fontWeight: FontWeight.bold)),
                ],
              ),
              Text('OVERS 16-20', style: AppTypography.labelSm(color: AppColors.onSurfaceVariant)),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: overs.map((ov) {
              final isPeak = ov['isPeak'] as bool;
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainer,
                  borderRadius: BorderRadius.circular(8),
                  border: isPeak ? Border.all(color: AppColors.primaryContainer.withValues(alpha: 0.5)) : null,
                ),
                child: Column(
                  children: [
                    Text(ov['ov'] as String, style: AppTypography.labelSm(color: AppColors.outline, fontSize: 9)),
                    const SizedBox(height: 2),
                    Text(
                      ov['crr'] as String,
                      style: AppTypography.scoreDisplay(
                        color: isPeak ? AppColors.primaryContainer : AppColors.primary,
                        fontSize: 16,
                      ),
                    ),
                    Text(
                      isPeak ? 'PEAK' : 'CRR',
                      style: AppTypography.labelSm(
                        color: isPeak ? AppColors.primaryContainer : AppColors.secondary,
                        fontSize: 8,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
