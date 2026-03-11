import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_heatmap_calendar/flutter_heatmap_calendar.dart';
import '../providers/note_provider.dart';
import '../providers/app_provider.dart';
import 'package:intl/intl.dart';

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final noteProvider = Provider.of<NoteProvider>(context);
    final appProvider = Provider.of<AppProvider>(context);
    final notes = noteProvider.notes;

    // Menghitung Heatmap Data
    Map<DateTime, int> heatmapData = {};
    for (var note in notes) {
      DateTime noteDate = DateTime.parse(note.date);
      DateTime date = DateTime(noteDate.year, noteDate.month, noteDate.day);
      heatmapData[date] = (heatmapData[date] ?? 0) + 1;
    }

    // Menghitung Data Grafik (7 hari terakhir)
    List<BarChartGroupData> barGroups = [];
    for (int i = 6; i >= 0; i--) {
      DateTime day = DateTime.now().subtract(Duration(days: i));
      int count = notes.where((n) {
        DateTime nDate = DateTime.parse(n.date);
        return nDate.year == day.year && 
               nDate.month == day.month && 
               nDate.day == day.day;
      }).length;
      
      barGroups.add(
        BarChartGroupData(
          x: 6 - i,
          barRods: [
            BarChartRodData(
              toY: count.toDouble(),
              color: appProvider.themeColor,
              width: 16,
              borderRadius: BorderRadius.circular(4),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Statistik & Analitik')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Aktivitas Menulis (Heatmap)', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            HeatMap(
              datasets: heatmapData,
              colorsets: {
                1: appProvider.themeColor.withValues(alpha: 0.2),
                2: appProvider.themeColor.withValues(alpha: 0.4),
                3: appProvider.themeColor.withValues(alpha: 0.6),
                4: appProvider.themeColor.withValues(alpha: 0.8),
                5: appProvider.themeColor,
              },
              onClick: (value) {
                if (value != null) {
                   ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(DateFormat('dd MMM yyyy').format(value))));
                }
              },
            ),
            const SizedBox(height: 30),
            const Text('Catatan 7 Hari Terakhir', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            SizedBox(
              height: 200,
              child: BarChart(
                BarChartData(
                  barGroups: barGroups,
                  borderData: FlBorderData(show: false),
                  titlesData: FlTitlesData(
                    leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          DateTime date = DateTime.now().subtract(Duration(days: 6 - value.toInt()));
                          return Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(DateFormat('E').format(date), style: const TextStyle(fontSize: 10)),
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 30),
            _buildStatCard('Total Catatan', notes.length.toString(), Icons.book, Colors.blue),
            _buildStatCard('Bulan Ini', notes.where((n) => DateTime.parse(n.date).month == DateTime.now().month).length.toString(), Icons.calendar_month, Colors.orange),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Card(
      child: ListTile(
        leading: Icon(icon, color: color),
        title: Text(title),
        trailing: Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
      ),
    );
  }
}
