import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../core/constants.dart';
import '../../providers/auth_provider.dart';
import '../../providers/progress_provider.dart';
import '../../models/progress_model.dart';
import '../shared/custom_button.dart';
import '../shared/custom_textfield.dart';

class ProgressTrackingScreen extends StatefulWidget {
  const ProgressTrackingScreen({Key? key}) : super(key: key);

  @override
  State<ProgressTrackingScreen> createState() => _ProgressTrackingScreenState();
}

class _ProgressTrackingScreenState extends State<ProgressTrackingScreen> {
  final _weightController = TextEditingController();
  final _fatController = TextEditingController();
  final _notesController = TextEditingController();

  @override
  void dispose() {
    _weightController.dispose();
    _fatController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _showLogProgressBottomSheet() {
    final progressProvider = Provider.of<ProgressProvider>(context, listen: false);
    final user = Provider.of<AuthProvider>(context, listen: false).userModel;

    _weightController.text = progressProvider.currentWeight.toString();
    _fatController.text = progressProvider.currentBodyFat.toString();
    _notesController.clear();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.base)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            top: AppSpacing.md,
            left: AppSpacing.md,
            right: AppSpacing.md,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Log Fitness Progress",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                const Text(
                  "Update your current metrics to track improvements.",
                  style: TextStyle(color: AppColors.onSurfaceVariant, fontSize: 13),
                ),
                const SizedBox(height: 20),
                CustomTextField(
                  controller: _weightController,
                  labelText: "Current Weight (kg)",
                  hintText: "e.g. 78.5",
                  prefixIcon: Icons.scale_rounded,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  controller: _fatController,
                  labelText: "Body Fat Percentage (%)",
                  hintText: "e.g. 16.2",
                  prefixIcon: Icons.percent_rounded,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  controller: _notesController,
                  labelText: "Quick Notes / Comments",
                  hintText: "How do you feel today?",
                  prefixIcon: Icons.note_alt_outlined,
                ),
                const SizedBox(height: 24),
                CustomButton(
                  text: "Save Progress Log",
                  onPressed: () async {
                    final weight = double.tryParse(_weightController.text) ?? 78.5;
                    final fat = double.tryParse(_fatController.text) ?? 16.2;
                    
                    // Simple simulated calculations
                    // Assume standard height = 1.83 m (John Doe height)
                    final height = 1.83;
                    final bmi = weight / (height * height);

                    if (user != null) {
                      await progressProvider.addProgressLog(
                        userId: user.uid,
                        weight: weight,
                        bmi: double.parse(bmi.toStringAsFixed(1)),
                        bodyFat: fat,
                        notes: _notesController.text,
                      );
                    }
                    if (mounted) Navigator.pop(context);
                  },
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final progressProvider = context.watch<ProgressProvider>();
    final logs = progressProvider.progressLogs;
    final streak = progressProvider.consecutiveDaysHitGoal;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          "Progress & Analytics",
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 22),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Metrics Row Grid
              Row(
                children: [
                  Expanded(
                    child: _buildMetricMiniCard(
                      "Weight",
                      "${progressProvider.currentWeight} kg",
                      Icons.scale_rounded,
                      AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _buildMetricMiniCard(
                      "BMI Score",
                      "${progressProvider.currentBmi}",
                      Icons.accessibility_new_rounded,
                      AppColors.secondary,
                      progressProvider.bmiRange,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _buildMetricMiniCard(
                      "Body Fat",
                      "${progressProvider.currentBodyFat}%",
                      Icons.percent_rounded,
                      AppColors.tertiary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Streak Warning Banner
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.tertiary.withOpacity(0.1),
                  borderRadius: AppRadius.baseBorder,
                  border: Border.all(color: AppColors.tertiary.withOpacity(0.2)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.workspace_premium_rounded, color: AppColors.tertiary, size: 28),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Streak Achievement!",
                            style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.onSurface),
                          ),
                          Text(
                            "Log at least once a week to maintain your active streak. Current: $streak days consecutively.",
                            style: const TextStyle(fontSize: 12, color: AppColors.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Weight history line graph container
              const Text(
                "Weight History (kg)",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.onSurface),
              ),
              const SizedBox(height: 12),
              Container(
                height: 220,
                padding: const EdgeInsets.only(top: 24, right: 20, left: 4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: AppRadius.baseBorder,
                  border: Border.all(color: AppColors.outlineVariant.withOpacity(0.3)),
                ),
                child: LineChart(
                  LineChartData(
                    gridData: const FlGridData(show: false),
                    titlesData: FlTitlesData(
                      rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          getTitlesWidget: (value, meta) {
                            switch (value.toInt()) {
                              case 0: return const Text("Jan");
                              case 1: return const Text("Feb");
                              case 2: return const Text("Mar");
                              case 3: return const Text("Apr");
                            }
                            return const Text("");
                          },
                          reservedSize: 22,
                        ),
                      ),
                    ),
                    borderData: FlBorderData(show: false),
                    lineBarsData: [
                      LineChartBarData(
                        spots: _getWeightSpots(logs),
                        isCurved: true,
                        color: AppColors.primary,
                        barWidth: 4,
                        isStrokeCapRound: true,
                        dotData: const FlDotData(show: true),
                        belowBarData: BarAreaData(
                          show: true,
                          color: AppColors.primary.withOpacity(0.15),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Monthly activity bar chart
              const Text(
                "Monthly Gym Activity (Sessions)",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.onSurface),
              ),
              const SizedBox(height: 12),
              Container(
                height: 200,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: AppRadius.baseBorder,
                  border: Border.all(color: AppColors.outlineVariant.withOpacity(0.3)),
                ),
                child: BarChart(
                  BarChartData(
                    gridData: const FlGridData(show: false),
                    borderData: FlBorderData(show: false),
                    titlesData: FlTitlesData(
                      rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          getTitlesWidget: (value, meta) {
                            switch (value.toInt()) {
                              case 0: return const Text("Jan");
                              case 1: return const Text("Feb");
                              case 2: return const Text("Mar");
                              case 3: return const Text("Apr");
                            }
                            return const Text("");
                          },
                        ),
                      ),
                    ),
                    barGroups: [
                      _buildBarGroup(0, 10),
                      _buildBarGroup(1, 12),
                      _buildBarGroup(2, 14),
                      _buildBarGroup(3, 16),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 28),

              CustomButton(
                text: "Log Today's Progress",
                icon: Icons.add,
                onPressed: _showLogProgressBottomSheet,
              ),
              const SizedBox(height: 28),
            ],
          ),
        ),
      ),
    );
  }

  List<FlSpot> _getWeightSpots(List<ProgressModel> logs) {
    if (logs.isEmpty) {
      return const [
        FlSpot(0, 82.0),
        FlSpot(1, 80.8),
        FlSpot(2, 79.7),
        FlSpot(3, 78.5),
      ];
    }
    final chronLogs = logs.reversed.toList();
    return List.generate(chronLogs.length, (index) {
      return FlSpot(index.toDouble(), chronLogs[index].weight);
    });
  }

  BarChartGroupData _buildBarGroup(int x, double y) {
    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(
          toY: y,
          color: AppColors.secondary,
          width: 22,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
        )
      ],
    );
  }

  Widget _buildMetricMiniCard(String title, String val, IconData icon, Color color, [String? sub]) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: AppRadius.baseBorder,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.01),
            blurRadius: 8,
            offset: const Offset(0, 4),
          )
        ],
        border: Border.all(color: AppColors.outlineVariant.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            title,
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.outline),
          ),
          const SizedBox(height: 4),
          Text(
            val,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.onSurface),
          ),
          if (sub != null) ...[
            const SizedBox(height: 2),
            Text(
              sub,
              style: TextStyle(fontSize: 9, color: color, fontWeight: FontWeight.bold),
            ),
          ],
        ],
      ),
    );
  }
}
