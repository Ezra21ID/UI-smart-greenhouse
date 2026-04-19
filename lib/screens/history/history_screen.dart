import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../models/sensor_data.dart';
import '../../providers/sensor_provider.dart';
import '../../widgets/app_bottom_navigation.dart';
import '../control/control_screen.dart';
import '../home/home_screen.dart';
import '../notification/notification_screen.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  static const String routeName = '/history';

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  _HistoryRange _selectedRange = _HistoryRange.sixHours;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: _SensorMetric.values.length,
      vsync: this,
    )..addListener(_handleTabChange);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadHistory();
    });
  }

  @override
  void dispose() {
    _tabController
      ..removeListener(_handleTabChange)
      ..dispose();
    super.dispose();
  }

  void _handleTabChange() {
    if (_tabController.indexIsChanging) {
      return;
    }

    setState(() {});
  }

  Future<void> _loadHistory() async {
    if (!mounted) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    final DateTime to = DateTime.now();
    final DateTime from = to.subtract(_selectedRange.duration);

    await context.read<SensorProvider>().loadHistory(from, to);

    if (!mounted) {
      return;
    }

    setState(() {
      _isLoading = false;
    });
  }

  void _selectRange(_HistoryRange range) {
    if (_selectedRange == range) {
      return;
    }

    setState(() {
      _selectedRange = range;
    });

    _loadHistory();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF6F8F3),
      appBar: AppBar(
        title: const Text(
          'Histori Sensor',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 10),
              child: Text(
                'Tinjau perubahan data sensor untuk 1, 6, atau 24 jam terakhir.',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF4A5B4D),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Wrap(
                spacing: 10,
                runSpacing: 8,
                children: _HistoryRange.values.map((_HistoryRange range) {
                  final bool selected = range == _selectedRange;

                  return ChoiceChip(
                    label: Text(range.label),
                    selected: selected,
                    labelStyle: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: selected ? Colors.white : const Color(0xFF36503A),
                    ),
                    selectedColor: const Color(0xFF2E7D32),
                    backgroundColor: Colors.white,
                    side: BorderSide(
                      color: selected
                          ? const Color(0xFF2E7D32)
                          : const Color(0xFFCAD7C8),
                    ),
                    onSelected: (_) => _selectRange(range),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 12),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: TabBar(
                controller: _tabController,
                indicatorSize: TabBarIndicatorSize.tab,
                dividerColor: Colors.transparent,
                indicator: BoxDecoration(
                  color: const Color(0xFF2E7D32),
                  borderRadius: BorderRadius.circular(16),
                ),
                labelColor: Colors.white,
                unselectedLabelColor: const Color(0xFF4E5D50),
                labelStyle: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
                tabs: const <Tab>[
                  Tab(text: 'Suhu'),
                  Tab(text: 'Kelembaban'),
                  Tab(text: 'Tanah'),
                  Tab(text: 'Cahaya'),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: Consumer<SensorProvider>(
                builder:
                    (BuildContext context, SensorProvider sensorProvider, _) {
                      if (_isLoading) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      final _SensorMetric metric =
                          _SensorMetric.values[_tabController.index];
                      final _ChartSeries series = _buildSeries(
                        history: sensorProvider.historySensor,
                        metric: metric,
                      );

                      if (series.points.isEmpty) {
                        return const _EmptyHistoryState();
                      }

                      return SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            _ChartCard(series: series),
                            const SizedBox(height: 16),
                            _SummaryCard(
                              series: series,
                              rangeLabel: _selectedRange.label,
                            ),
                          ],
                        ),
                      );
                    },
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: AppBottomNavigation(
        currentIndex: 2,
        onTap: (int index) => _onNavigationTapped(context, index),
      ),
    );
  }

  void _onNavigationTapped(BuildContext context, int index) {
    switch (index) {
      case 0:
        Navigator.pushReplacementNamed(context, HomeScreen.routeName);
        return;
      case 1:
        Navigator.pushReplacementNamed(context, ControlScreen.routeName);
        return;
      case 2:
        return;
      case 3:
        Navigator.pushReplacementNamed(context, NotificationScreen.routeName);
        return;
    }
  }

  _ChartSeries _buildSeries({
    required List<SensorData> history,
    required _SensorMetric metric,
  }) {
    final List<_HistoryPoint> points = <_HistoryPoint>[];

    for (int index = 0; index < history.length; index++) {
      final SensorData data = history[index];
      points.add(
        _HistoryPoint(
          index: index.toDouble(),
          timestamp: data.timestamp,
          value: metric.valueOf(data),
        ),
      );
    }

    if (points.isEmpty) {
      return _ChartSeries.empty(metric);
    }

    final List<double> values = points
        .map((_HistoryPoint point) => point.value)
        .toList();
    final double maxValue = values.reduce(math.max);
    final double minValue = values.reduce(math.min);
    final double average =
        values.reduce((double a, double b) => a + b) / values.length;
    final double? threshold = metric.threshold;

    double chartMin = minValue;
    double chartMax = maxValue;

    if (threshold != null) {
      chartMin = math.min(chartMin, threshold);
      chartMax = math.max(chartMax, threshold);
    }

    final double span = chartMax - chartMin;
    final double padding = span == 0
        ? math.max(1.0, chartMax.abs() * 0.15)
        : span * 0.15;

    return _ChartSeries(
      metric: metric,
      points: points,
      highest: maxValue,
      lowest: minValue,
      average: average,
      minY: chartMin - padding,
      maxY: chartMax + padding,
      maxX: points.length == 1 ? 1.0 : (points.length - 1).toDouble(),
    );
  }
}

enum _HistoryRange {
  oneHour('1 Jam', Duration(hours: 1)),
  sixHours('6 Jam', Duration(hours: 6)),
  twentyFourHours('24 Jam', Duration(hours: 24));

  const _HistoryRange(this.label, this.duration);

  final String label;
  final Duration duration;
}

enum _SensorMetric {
  suhu(
    label: 'Suhu',
    color: AppConstants.MERAH,
    unit: '°C',
    threshold: AppConstants.SUHU_MAX,
  ),
  kelembaban(
    label: 'Kelembaban',
    color: AppConstants.BIRU,
    unit: '%',
    threshold: null,
  ),
  tanah(
    label: 'Tanah',
    color: Color(0xFF795548),
    unit: '%',
    threshold: AppConstants.TANAH_MIN,
  ),
  cahaya(
    label: 'Cahaya',
    color: Color(0xFFFFC107),
    unit: 'lux',
    threshold: AppConstants.CAHAYA_MIN,
  );

  const _SensorMetric({
    required this.label,
    required this.color,
    required this.unit,
    required this.threshold,
  });

  final String label;
  final Color color;
  final String unit;
  final double? threshold;

  double valueOf(SensorData data) {
    switch (this) {
      case _SensorMetric.suhu:
        return data.suhu;
      case _SensorMetric.kelembaban:
        return data.kelembaban_udara;
      case _SensorMetric.tanah:
        return data.kelembaban_tanah;
      case _SensorMetric.cahaya:
        return data.cahaya;
    }
  }
}

class _HistoryPoint {
  const _HistoryPoint({
    required this.index,
    required this.timestamp,
    required this.value,
  });

  final double index;
  final DateTime timestamp;
  final double value;
}

class _ChartSeries {
  const _ChartSeries({
    required this.metric,
    required this.points,
    required this.highest,
    required this.lowest,
    required this.average,
    required this.minY,
    required this.maxY,
    required this.maxX,
  });

  factory _ChartSeries.empty(_SensorMetric metric) {
    return _ChartSeries(
      metric: metric,
      points: const <_HistoryPoint>[],
      highest: 0,
      lowest: 0,
      average: 0,
      minY: 0,
      maxY: 1,
      maxX: 1.0,
    );
  }

  final _SensorMetric metric;
  final List<_HistoryPoint> points;
  final double highest;
  final double lowest;
  final double average;
  final double minY;
  final double maxY;
  final double maxX;
}

class _ChartCard extends StatelessWidget {
  const _ChartCard({required this.series});

  final _ChartSeries series;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 14,
                height: 14,
                decoration: BoxDecoration(
                  color: series.metric.color,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                '${series.metric.label} (${series.metric.unit})',
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF17311B),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(height: 320, child: LineChart(_buildChartData(context))),
        ],
      ),
    );
  }

  LineChartData _buildChartData(BuildContext context) {
    final List<FlSpot> spots = series.points
        .map((_HistoryPoint point) => FlSpot(point.index, point.value))
        .toList();
    final Set<int> labelIndexes = _buildLabelIndexes(series.points.length);

    return LineChartData(
      minX: 0,
      maxX: series.maxX,
      minY: series.minY,
      maxY: series.maxY,
      lineTouchData: LineTouchData(
        handleBuiltInTouches: true,
        touchTooltipData: LineTouchTooltipData(
          tooltipRoundedRadius: 16,
          fitInsideHorizontally: true,
          fitInsideVertically: true,
          tooltipPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 10,
          ),
          tooltipBorder: BorderSide(
            color: series.metric.color.withValues(alpha: 0.35),
          ),
          getTooltipColor: (_) => const Color(0xFF102416),
          getTooltipItems: (List<LineBarSpot> touchedSpots) {
            return touchedSpots.map((LineBarSpot touchedSpot) {
              final _HistoryPoint point = series.points[touchedSpot.x.toInt()];
              final String formattedTime = DateFormat(
                'HH:mm',
              ).format(point.timestamp);

              return LineTooltipItem(
                '${point.value.toStringAsFixed(1)} ${series.metric.unit}\n',
                const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  fontSize: 15,
                ),
                children: <TextSpan>[
                  TextSpan(
                    text: formattedTime,
                    style: const TextStyle(
                      color: Color(0xFFB9D4BE),
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                ],
              );
            }).toList();
          },
        ),
        getTouchedSpotIndicator:
            (LineChartBarData barData, List<int> spotIndexes) {
              return spotIndexes.map((int index) {
                return TouchedSpotIndicatorData(
                  FlLine(
                    color: series.metric.color.withValues(alpha: 0.55),
                    strokeWidth: 2,
                    dashArray: const <int>[6, 4],
                  ),
                  FlDotData(
                    getDotPainter:
                        (
                          FlSpot spot,
                          double percent,
                          LineChartBarData bar,
                          int spotIndex,
                        ) {
                          return FlDotCirclePainter(
                            radius: 5,
                            color: Colors.white,
                            strokeWidth: 3,
                            strokeColor: series.metric.color,
                          );
                        },
                  ),
                );
              }).toList();
            },
      ),
      gridData: FlGridData(
        show: true,
        horizontalInterval: _horizontalInterval(series.minY, series.maxY),
        getDrawingHorizontalLine: (_) =>
            FlLine(color: const Color(0xFFE2EAE0), strokeWidth: 1),
        getDrawingVerticalLine: (_) =>
            FlLine(color: const Color(0xFFF1F5EF), strokeWidth: 1),
      ),
      borderData: FlBorderData(
        show: true,
        border: const Border(
          left: BorderSide(color: Color(0xFFD6E0D2)),
          bottom: BorderSide(color: Color(0xFFD6E0D2)),
          top: BorderSide.none,
          right: BorderSide.none,
        ),
      ),
      extraLinesData: ExtraLinesData(
        horizontalLines: series.metric.threshold == null
            ? const <HorizontalLine>[]
            : <HorizontalLine>[
                HorizontalLine(
                  y: series.metric.threshold!,
                  color: AppConstants.MERAH,
                  strokeWidth: 2,
                  dashArray: const <int>[8, 4],
                ),
              ],
      ),
      titlesData: FlTitlesData(
        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        rightTitles: const AxisTitles(
          sideTitles: SideTitles(showTitles: false),
        ),
        leftTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 52,
            interval: _horizontalInterval(series.minY, series.maxY),
            getTitlesWidget: (double value, TitleMeta meta) {
              return Text(
                value.toStringAsFixed(0),
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF5B6B5D),
                ),
              );
            },
          ),
        ),
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 34,
            interval: 1,
            getTitlesWidget: (double value, TitleMeta meta) {
              final int index = value.round();

              if (!labelIndexes.contains(index) ||
                  index < 0 ||
                  index >= series.points.length) {
                return const SizedBox.shrink();
              }

              return Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  DateFormat('HH:mm').format(series.points[index].timestamp),
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF5B6B5D),
                  ),
                ),
              );
            },
          ),
        ),
      ),
      lineBarsData: <LineChartBarData>[
        LineChartBarData(
          spots: spots,
          isCurved: true,
          curveSmoothness: 0.28,
          preventCurveOverShooting: true,
          barWidth: 4,
          color: series.metric.color,
          isStrokeCapRound: true,
          belowBarData: BarAreaData(
            show: true,
            color: series.metric.color.withValues(alpha: 0.12),
          ),
          dotData: FlDotData(
            show: true,
            getDotPainter:
                (FlSpot spot, double percent, LineChartBarData bar, int index) {
                  return FlDotCirclePainter(
                    radius: 3.2,
                    color: series.metric.color,
                    strokeWidth: 0,
                  );
                },
          ),
        ),
      ],
    );
  }

  Set<int> _buildLabelIndexes(int count) {
    if (count <= 1) {
      return <int>{0};
    }

    final Set<int> indexes = <int>{
      0,
      count - 1,
      count ~/ 4,
      count ~/ 2,
      (count * 3) ~/ 4,
    };

    return indexes.where((int index) => index >= 0 && index < count).toSet();
  }

  double _horizontalInterval(double minY, double maxY) {
    final double span = maxY - minY;
    if (span <= 0) {
      return 1;
    }

    return math.max(1.0, span / 4);
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.series, required this.rangeLabel});

  final _ChartSeries series;
  final String rangeLabel;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x12000000),
            blurRadius: 16,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'Ringkasan $rangeLabel',
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w900,
              color: Color(0xFF17311B),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: <Widget>[
              Expanded(
                child: _StatTile(
                  label: 'Tertinggi',
                  value:
                      '${series.highest.toStringAsFixed(1)} ${series.metric.unit}',
                  color: series.metric.color,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _StatTile(
                  label: 'Terendah',
                  value:
                      '${series.lowest.toStringAsFixed(1)} ${series.metric.unit}',
                  color: const Color(0xFF546E7A),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _StatTile(
                  label: 'Rata-rata',
                  value:
                      '${series.average.toStringAsFixed(1)} ${series.metric.unit}',
                  color: const Color(0xFF2E7D32),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.09),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: Color(0xFF536457),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w900,
              color: Color(0xFF17311B),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyHistoryState extends StatelessWidget {
  const _EmptyHistoryState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: const Color(0xFFEAF3E5),
                borderRadius: BorderRadius.circular(32),
              ),
              child: const Icon(
                Icons.query_stats_rounded,
                size: 62,
                color: Color(0xFF7A9A73),
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'Belum ada data',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w900,
                color: Color(0xFF17311B),
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Data sensor untuk periode ini belum tersimpan. Tunggu data '
              'baru masuk lalu buka histori lagi.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: Color(0xFF5A6A5D),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
