import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../theme/app_motion.dart';
import '../models/fixture_model.dart';
import '../data/mock_cricket_data.dart';

class FixturesScreen extends StatefulWidget {
  final ValueChanged<FixtureModel>? onOpenMatchCenter;

  const FixturesScreen({super.key, this.onOpenMatchCenter});

  @override
  State<FixturesScreen> createState() => _FixturesScreenState();
}

class _FixturesScreenState extends State<FixturesScreen> {
  int _selectedDateNumber = 27; // Default Sun 27
  String _activeFilter = 'All'; // 'All', 'Today', 'Upcoming', 'Results'
  final List<String> _filterChips = ['All', 'Today', 'Upcoming', 'Results'];
  late List<FixtureModel> _fixtures;

  final List<Map<String, dynamic>> _dateList = [
    {'day': 'Thu', 'number': 24},
    {'day': 'Fri', 'number': 25},
    {'day': 'Sat', 'number': 26},
    {'day': 'Sun', 'number': 27},
    {'day': 'Mon', 'number': 28},
    {'day': 'Tue', 'number': 29},
    {'day': 'Wed', 'number': 30},
  ];

  @override
  void initState() {
    super.initState();
    _fixtures = List.from(MockCricketData.fixturesList);
  }

  @override
  Widget build(BuildContext context) {
    final filteredFixtures = _fixtures.where((f) {
      if (_activeFilter == 'Today') {
        return f.dateNumber == 27;
      } else if (_activeFilter == 'Upcoming') {
        return f.status.toUpperCase() != 'COMPLETED';
      } else if (_activeFilter == 'Results') {
        return f.status.toUpperCase() == 'COMPLETED';
      }
      return f.dateNumber == _selectedDateNumber;
    }).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 90, 16, 110),
      children: [
        // Top Utility Strip: Time Zone & Filter Button
        _buildContextStrip(),
        const SizedBox(height: 10),

        // Filter Chips Row
        _buildFilterChipsRow(),
        const SizedBox(height: 12),

        // Horizontal Interactive Date Scroller
        _buildDateScroller(),
        const SizedBox(height: 16),

        // Fixtures for selected day / filter with AnimatedSwitcher
        AnimatedSwitcher(
          duration: AppMotion.durationFast, // 180ms
          switchInCurve: AppMotion.curveStandard,
          switchOutCurve: AppMotion.curveStandard,
          transitionBuilder: (child, animation) {
            final inOffset = Tween<Offset>(
              begin: const Offset(0.0, 0.05), // +10px equivalent
              end: Offset.zero,
            ).animate(animation);

            return SlideTransition(
              position: inOffset,
              child: FadeTransition(
                opacity: animation,
                child: child,
              ),
            );
          },
          child: KeyedSubtree(
            key: ValueKey('fixtures_${_activeFilter}_$_selectedDateNumber'),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (filteredFixtures.isEmpty)
                  _buildEmptyState()
                else
                  ...filteredFixtures.map((fixture) => _buildFixtureCard(fixture)),
              ],
            ),
          ),
        ),

        const SizedBox(height: 20),
        // All Upcoming Tournament Highlights
        _buildUpcomingTournamentsBanner(),
      ],
    );
  }

  Widget _buildFilterChipsRow() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: _filterChips.map((filter) {
          final isSelected = _activeFilter == filter;
          return GestureDetector(
            onTap: () {
              setState(() => _activeFilter = filter);
            },
            child: AnimatedContainer(
              duration: AppMotion.durationFast,
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primaryContainer : AppColors.surfaceContainer,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isSelected ? AppColors.primaryContainer : AppColors.outlineVariant.withValues(alpha: 0.3),
                ),
              ),
              child: Text(
                filter,
                style: AppTypography.labelSm(
                  color: isSelected ? AppColors.onPrimaryContainer : AppColors.onSurfaceVariant,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildContextStrip() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Row(
            children: [
              const Icon(Icons.schedule_rounded, size: 16, color: AppColors.secondary),
              const SizedBox(width: 6),
              Flexible(
                child: RichText(
                  overflow: TextOverflow.ellipsis,
                  text: TextSpan(
                    style: AppTypography.labelSm(color: AppColors.onSurfaceVariant),
                    children: [
                      const TextSpan(text: 'MATCH TIMES IN '),
                      TextSpan(
                        text: 'IST (UTC +5:30)',
                        style: TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.tune_rounded, size: 14, color: AppColors.onSurface),
              const SizedBox(width: 4),
              Text('Filters', style: AppTypography.labelSm(color: AppColors.onSurface)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDateScroller() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: _dateList.map((d) {
          final isSelected = d['number'] == _selectedDateNumber;
          return GestureDetector(
            onTap: () {
              setState(() => _selectedDateNumber = d['number'] as int);
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 54,
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primaryContainer : AppColors.surfaceContainer,
                borderRadius: BorderRadius.circular(14),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: AppColors.primaryContainer.withValues(alpha: 0.35),
                          blurRadius: 10,
                        ),
                      ]
                    : null,
              ),
              child: Column(
                children: [
                  Text(
                    (d['day'] as String).toUpperCase(),
                    style: AppTypography.labelSm(
                      color: isSelected ? AppColors.onPrimaryContainer : AppColors.outline,
                      fontSize: 10,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${d['number']}',
                    style: AppTypography.headlineMd(
                      color: isSelected ? AppColors.onPrimaryContainer : AppColors.primary,
                      fontSize: 18,
                    ),
                  ),
                  if (d['number'] == 27) ...[
                    const SizedBox(height: 2),
                    Container(
                      width: 4,
                      height: 4,
                      decoration: BoxDecoration(
                        color: isSelected ? AppColors.onPrimaryContainer : AppColors.secondary,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildFixtureCard(FixtureModel fixture) {
    final bool isLive = fixture.status == 'LIVE';
    final bool isResult = fixture.status == 'RESULT';

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => widget.onOpenMatchCenter?.call(fixture),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surfaceContainer,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isLive
                ? AppColors.primaryContainer.withValues(alpha: 0.35)
                : AppColors.outlineVariant.withValues(alpha: 0.18),
          ),
          boxShadow: isLive
              ? [
                  BoxShadow(
                    color: AppColors.primaryContainer.withValues(alpha: 0.08),
                    blurRadius: 16,
                  ),
                ]
              : null,
        ),
        child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header: Tournament + Stage & Status Tag
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    fixture.tournament.toUpperCase(),
                    style: AppTypography.labelSm(color: AppColors.primaryContainer, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    fixture.stage,
                    style: AppTypography.bodySm(color: AppColors.onSurfaceVariant),
                  ),
                ],
              ),
              if (isLive) ...[
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.secondary.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.secondary.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: const BoxDecoration(
                          color: AppColors.secondary,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'LIVE',
                        style: AppTypography.labelSm(color: AppColors.secondary, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ] else if (isResult) ...[
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    'RESULT',
                    style: AppTypography.labelSm(color: AppColors.onSurfaceVariant, fontWeight: FontWeight.bold),
                  ),
                ),
              ] else ...[
                Text(
                  fixture.timeIST,
                  style: AppTypography.labelMd(color: AppColors.primary, fontWeight: FontWeight.bold),
                ),
              ],
            ],
          ),
          const SizedBox(height: 12),

          // Matchup Row (Team 1 vs Team 2)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Team 1
              Expanded(
                child: Row(
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AppColors.surfaceContainerHigh,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        fixture.team1Code,
                        style: AppTypography.headlineMd(color: AppColors.primary, fontSize: 13),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        fixture.team1,
                        style: AppTypography.headlineMd(color: AppColors.primary, fontSize: 16),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),

              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                margin: const EdgeInsets.symmetric(horizontal: 8),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text('VS', style: AppTypography.labelSm(color: AppColors.outline, fontWeight: FontWeight.bold)),
              ),

              // Team 2
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Text(
                        fixture.team2,
                        textAlign: TextAlign.right,
                        style: AppTypography.headlineMd(color: AppColors.primary, fontSize: 16),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      width: 32,
                      height: 32,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AppColors.surfaceContainerHigh,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        fixture.team2Code,
                        style: AppTypography.headlineMd(color: AppColors.onSurface, fontSize: 13),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Venue & Countdown / Result Strip
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      const Icon(Icons.location_on_outlined, size: 14, color: AppColors.onSurfaceVariant),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          fixture.venue,
                          style: AppTypography.bodySm(color: AppColors.onSurfaceVariant),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  fixture.countdown ?? fixture.resultText ?? fixture.timeIST,
                  style: AppTypography.labelSm(
                    color: isLive
                        ? AppColors.secondary
                        : isResult
                            ? AppColors.primaryContainer
                            : AppColors.onSurface,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),

          // Bottom Action Bar: Head-to-Head & Reminder Toggle
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  fixture.headToHead,
                  style: AppTypography.labelSm(color: AppColors.outline, fontSize: 9),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (isLive) ...[
                    GestureDetector(
                      onTap: () => widget.onOpenMatchCenter?.call(fixture),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: AppColors.primaryContainer,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            Text(
                              'Match Center',
                              style: AppTypography.labelSm(color: AppColors.onPrimaryContainer, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(width: 4),
                            const Icon(Icons.arrow_forward_rounded, size: 12, color: AppColors.onPrimaryContainer),
                          ],
                        ),
                      ),
                    ),
                  ] else ...[
                    GestureDetector(
                      onTap: () {
                        final idx = _fixtures.indexWhere((f) => f.id == fixture.id);
                        if (idx != -1) {
                          setState(() {
                            _fixtures[idx] = fixture.copyWith(hasReminder: !fixture.hasReminder);
                          });
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              backgroundColor: AppColors.surfaceContainerHigh,
                              content: Text(
                                _fixtures[idx].hasReminder
                                    ? 'Reminder set for ${fixture.team1Code} vs ${fixture.team2Code}'
                                    : 'Reminder cancelled',
                                style: AppTypography.bodySm(color: AppColors.primary),
                              ),
                              duration: const Duration(seconds: 1),
                            ),
                          );
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: fixture.hasReminder
                              ? AppColors.primaryContainer.withValues(alpha: 0.15)
                              : AppColors.surfaceContainerHigh,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              fixture.hasReminder ? Icons.notifications_active_rounded : Icons.notifications_none_rounded,
                              size: 14,
                              color: fixture.hasReminder ? AppColors.primaryContainer : AppColors.onSurfaceVariant,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              fixture.hasReminder ? 'Reminder Set' : 'Remind Me',
                              style: AppTypography.labelSm(
                                color: fixture.hasReminder ? AppColors.primaryContainer : AppColors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ],
      ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.all(32),
      alignment: Alignment.center,
      child: Column(
        children: [
          const Icon(Icons.event_busy_rounded, size: 48, color: AppColors.outline),
          const SizedBox(height: 12),
          Text(
            'No matches scheduled on this day',
            style: AppTypography.headlineMd(color: AppColors.onSurfaceVariant, fontSize: 16),
          ),
          const SizedBox(height: 4),
          Text(
            'Select Sunday 27 to view ICC Final & IPL Matches',
            style: AppTypography.bodySm(color: AppColors.outline),
          ),
        ],
      ),
    );
  }

  Widget _buildUpcomingTournamentsBanner() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.outlineVariant.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('UPCOMING CALENDAR SPOTLIGHT', style: AppTypography.labelSm(color: AppColors.secondary, fontWeight: FontWeight.bold)),
              const Icon(Icons.calendar_month_rounded, size: 18, color: AppColors.secondary),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Champions Trophy 2026 starts Nov 14',
            style: AppTypography.headlineMd(color: AppColors.primary, fontSize: 16),
          ),
          const SizedBox(height: 4),
          Text(
            '8 top ranked teams competing across 3 venues. Fixtures announcing this Friday.',
            style: AppTypography.bodySm(color: AppColors.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
