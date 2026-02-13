import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:diary_story/features/diary/presentation/providers/diary_provider.dart';
import 'package:diary_story/features/diary/data/models/mood_model.dart';

/// Mood analytics and tracking screen
class MoodAnalyticsScreen extends ConsumerStatefulWidget {
  const MoodAnalyticsScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<MoodAnalyticsScreen> createState() => _MoodAnalyticsScreenState();
}

class _MoodAnalyticsScreenState extends ConsumerState<MoodAnalyticsScreen> {
  late DateTime _startDate;
  late DateTime _endDate;
  String _period = 'week';

  @override
  void initState() {
    super.initState();
    _setDateRange('week');
  }

  void _setDateRange(String period) {
    final now = DateTime.now();
    setState(() {
      _period = period;
      switch (period) {
        case 'week':
          _endDate = now;
          _startDate = now.subtract(const Duration(days: 7));
          break;
        case 'month':
          _endDate = now;
          _startDate = DateTime(now.year, now.month - 1, now.day);
          break;
        case 'year':
          _endDate = now;
          _startDate = DateTime(now.year - 1, now.month, now.day);
          break;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final moodData = ref.watch(
      moodAnalyticsProvider(
        DateRange(start: _startDate, end: _endDate),
      ),
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mood Analytics'),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Period selector
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: ['week', 'month', 'year'].map((period) {
                  final isSelected = _period == period;
                  return Expanded(
                    child: GestureDetector(
                      onTap: () => _setDateRange(period),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? Theme.of(context).colorScheme.primary
                              : Colors.grey.shade200,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Center(
                          child: Text(
                            period.capitalize(),
                            style: TextStyle(
                              color: isSelected ? Colors.white : Colors.black,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList().separated(const SizedBox(width: 8)),
              ),
            ),
            // Line chart for mood trend
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Mood Trend',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 300,
                      child: moodData.when(
                        data: (data) => _buildMoodChart(data),
                        loading: () => const Center(
                          child: CircularProgressIndicator.adaptive(),
                        ),
                        error: (err, stack) => Center(
                          child: Text('Error loading data: $err'),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Mood distribution pie chart
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Mood Distribution',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 300,
                      child: moodData.when(
                        data: (data) => _buildMoodDistribution(data),
                        loading: () => const Center(
                          child: CircularProgressIndicator.adaptive(),
                        ),
                        error: (err, stack) => Center(
                          child: Text('Error loading data: $err'),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Mood statistics
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Statistics',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 16),
                    moodData.when(
                      data: (data) => _buildMoodStats(data, context),
                      loading: () => const Center(
                        child: CircularProgressIndicator.adaptive(),
                      ),
                      error: (err, stack) => Center(
                        child: Text('Error loading data: $err'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMoodChart(List<MoodAnalyticData> data) {
    if (data.isEmpty) {
      return const Center(
        child: Text('No entries in this period', style: TextStyle(color: Colors.grey)),
      );
    }

    // Sort by date for the line chart
    final sorted = List<MoodAnalyticData>.from(data)
      ..sort((a, b) => a.date.compareTo(b.date));

    return LineChart(
      LineChartData(
        gridData: const FlGridData(show: false),
        titlesData: const FlTitlesData(show: false),
        borderData: FlBorderData(show: false),
        minY: 0,
        maxY: 10,
        lineBarsData: [
          LineChartBarData(
            spots: sorted.asMap().entries.map((e) {
              return FlSpot(e.key.toDouble(), e.value.intensity.toDouble());
            }).toList(),
            isCurved: true,
            color: Theme.of(context).colorScheme.primary,
            barWidth: 3,
            dotData: const FlDotData(show: true),
            belowBarData: BarAreaData(
              show: true,
              color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.15),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMoodDistribution(List<MoodAnalyticData> data) {
    if (data.isEmpty) {
      return const Center(
        child: Text('No entries in this period', style: TextStyle(color: Colors.grey)),
      );
    }

    // Group by mood
    final moodCounts = <String, int>{};
    for (final entry in data) {
      moodCounts[entry.mood] = (moodCounts[entry.mood] ?? 0) + 1;
    }

    final colors = [
      Colors.amber,
      Colors.blue,
      Colors.red,
      Colors.green,
      Colors.purple,
      Colors.orange,
      Colors.teal,
      Colors.pink,
      Colors.cyan,
      Colors.indigo,
      Colors.lime,
      Colors.brown,
    ];

    int colorIndex = 0;
    return PieChart(
      PieChartData(
        sections: moodCounts.entries.map((entry) {
          final preset = MoodPresets.getMoodByLabel(entry.key);
          final color = colors[colorIndex++ % colors.length];
          return PieChartSectionData(
            value: entry.value.toDouble(),
            title: '${preset.emoji} ${entry.key}',
            titleStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white),
            radius: 80,
            color: color,
          );
        }).toList(),
        sectionsSpace: 2,
      ),
    );
  }

  Widget _buildMoodStats(List<MoodAnalyticData> data, BuildContext context) {
    if (data.isEmpty) {
      return const Center(
        child: Text('No entries in this period', style: TextStyle(color: Colors.grey)),
      );
    }

    final avgIntensity = data.fold<double>(0, (sum, entry) => sum + entry.intensity) / data.length;

    // Find most common mood
    final moodCounts = <String, int>{};
    for (final entry in data) {
      moodCounts[entry.mood] = (moodCounts[entry.mood] ?? 0) + 1;
    }
    final topMood = moodCounts.entries.reduce((a, b) => a.value >= b.value ? a : b).key;
    final topPreset = MoodPresets.getMoodByLabel(topMood);

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildStatCard(context, 'Entries', data.length.toString()),
            _buildStatCard(context, 'Avg Intensity', '${avgIntensity.toStringAsFixed(1)}/10'),
            _buildStatCard(context, 'Top Mood', '${topPreset.emoji} $topMood'),
          ],
        ),
      ],
    );
  }

  Widget _buildStatCard(BuildContext context, String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Colors.grey.shade600,
              ),
        ),
      ],
    );
  }
}

extension on List {
  List<Widget> separated(Widget separator) {
    final list = <Widget>[];
    for (int i = 0; i < length; i++) {
      list.add(this[i] as Widget);
      if (i < length - 1) {
        list.add(separator);
      }
    }
    return list;
  }
}

extension StringExtension on String {
  String capitalize() {
    return '${this[0].toUpperCase()}${substring(1)}';
  }
}
