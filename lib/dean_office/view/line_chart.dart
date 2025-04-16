import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class CustomLineChart extends StatelessWidget {
  const CustomLineChart({super.key, required this.isShowingMainData});

  final bool isShowingMainData;

  @override
  Widget build(BuildContext context) {
    return LineChart(
      isShowingMainData ? sampleMonthlyData : sampleWeeklyData,
      duration: const Duration(milliseconds: 250),
    );
  }

  // Monthly data (dummy)
  LineChartData get sampleMonthlyData => LineChartData(
        lineTouchData: lineTouchData,
        gridData: gridData,
        titlesData: titlesMonthlyData,
        borderData: borderData,
        lineBarsData: monthlyLineBarsData,
        minX: 0,
        maxX: 12,
        maxY: 6,
        minY: 0,
      );

  // Weekly data (dummy)
  LineChartData get sampleWeeklyData => LineChartData(
        lineTouchData: lineTouchData,
        gridData: gridData,
        titlesData: titlesWeeklyData,
        borderData: borderData,
        lineBarsData: weeklyLineBarsData,
        minX: 0,
        maxX: 6,
        maxY: 4,
        minY: 0,
      );

  LineTouchData get lineTouchData => LineTouchData(
        handleBuiltInTouches: true,
        touchTooltipData: LineTouchTooltipData(
          getTooltipColor: (touchedSpot) => Colors.blueGrey.withOpacity(0.8),
        ),
      );

  FlTitlesData get titlesMonthlyData => FlTitlesData(
        bottomTitles: AxisTitles(
          sideTitles: bottomTitlesMonthly,
        ),
      leftTitles: const AxisTitles(
          sideTitles:  SideTitles(showTitles: false),),
          topTitles: const AxisTitles(
          sideTitles:  SideTitles(showTitles: false),),
          rightTitles:  const AxisTitles(
          sideTitles:  SideTitles(showTitles: false),),
      );

  FlTitlesData get titlesWeeklyData => FlTitlesData(
        bottomTitles: AxisTitles(
          sideTitles: bottomTitlesWeekly,
        ),
        leftTitles: const AxisTitles(
          sideTitles:  SideTitles(showTitles: false),),
          topTitles: const AxisTitles(
          sideTitles:  SideTitles(showTitles: false),),
          rightTitles:  const AxisTitles(
          sideTitles:  SideTitles(showTitles: false),),
      );

  List<LineChartBarData> get monthlyLineBarsData => [
        lineChartBarData1Monthly,
        lineChartBarData2Monthly,
      ];

  List<LineChartBarData> get weeklyLineBarsData => [
        lineChartBarData1Weekly,
        lineChartBarData2Weekly,
      ];

  // Monthly data lines (dummy)
  LineChartBarData get lineChartBarData1Monthly => LineChartBarData(
        isCurved: true,
        color: Colors.blueAccent,
        barWidth: 4,
        isStrokeCapRound: true,
        belowBarData: BarAreaData(show: false),
        spots: const [
          FlSpot(0, 1),
          FlSpot(2, 3),
          FlSpot(4, 2),
          FlSpot(6, 4),
          FlSpot(8, 3),
          FlSpot(10, 5),
          FlSpot(12, 2),
        ],
      );

  LineChartBarData get lineChartBarData2Monthly => LineChartBarData(
        isCurved: true,
        color: Colors.redAccent,
        barWidth: 4,
        isStrokeCapRound: true,
        belowBarData: BarAreaData(show: false),
        spots: const [
          FlSpot(0, 2),
          FlSpot(2, 4),
          FlSpot(4, 1),
          FlSpot(6, 3),
          FlSpot(8, 2),
          FlSpot(10, 4),
          FlSpot(12, 3),
        ],
      );

  // Weekly data lines (dummy)
  LineChartBarData get lineChartBarData1Weekly => LineChartBarData(
        isCurved: true,
        color: Colors.greenAccent,
        barWidth: 4,
        isStrokeCapRound: true,
        belowBarData: BarAreaData(show: false),
        spots: const [
          FlSpot(0, 1),
          FlSpot(1, 2),
          FlSpot(2, 3),
          FlSpot(3, 4),
          FlSpot(4, 2),
          FlSpot(5, 3),
        ],
      );

  LineChartBarData get lineChartBarData2Weekly => LineChartBarData(
        isCurved: true,
        color: Theme.of(Get.context!).colorScheme.secondary,
        barWidth: 4,
        isStrokeCapRound: true,
        belowBarData: BarAreaData(show: false),
        spots: const [
          FlSpot(0, 2),
          FlSpot(1, 1),
          FlSpot(2, 4),
          FlSpot(3, 3),
          FlSpot(4, 2),
          FlSpot(5, 4),
        ],
      );


  // Monthly labels
  Widget bottomTitleWidgetsMonthly(double value, TitleMeta meta) {
    const style = TextStyle(
      fontWeight: FontWeight.bold,
      fontSize: 16,
    );
    String text;
    switch (value.toInt()) {
      case 0:
        text = 'Jan';
        break;
      case 2:
        text = 'Mar';
        break;
      case 4:
        text = 'May';
        break;
      case 6:
        text = 'Jul';
        break;
      case 8:
        text = 'Sep';
        break;
      case 10:
        text = 'Nov';
        break;
      case 12:
        text = 'Dec';
        break;
      default:
        return const Text('');
    }
    return Text(text, style: style, textAlign: TextAlign.center);
  }

  SideTitles get bottomTitlesMonthly => SideTitles(
        showTitles: true,
        reservedSize: 32,
        interval: 2,
        getTitlesWidget: bottomTitleWidgetsMonthly,
      );

  // Weekly labels
  Widget bottomTitleWidgetsWeekly(double value, TitleMeta meta) {
    const style = TextStyle(
      fontWeight: FontWeight.bold,
      fontSize: 16,
    );
    String text;
    switch (value.toInt()) {
      case 0:
        text = 'Mon';
        break;
      case 1:
        text = 'Tue';
        break;
      case 2:
        text = 'Wed';
        break;
      case 3:
        text = 'Thu';
        break;
      case 4:
        text = 'Fri';
        break;
      case 5:
        text = 'Sat';
        break;
      case 6:
        text = 'Sun';
        break;
      default:
        return const Text('');
    }
    return Text(text, style: style, textAlign: TextAlign.center);
  }

  SideTitles get bottomTitlesWeekly => SideTitles(
        showTitles: true,
        reservedSize: 32,
        interval: 1,
        getTitlesWidget: bottomTitleWidgetsWeekly,
      );

  FlGridData get gridData => const FlGridData(show: false);

  FlBorderData get borderData => FlBorderData(
        show: false,
        border: Border(
          bottom: BorderSide(color: Colors.blueAccent.withOpacity(0.2), width: 4),
          left: const BorderSide(color: Colors.transparent),
          right: const BorderSide(color: Colors.transparent),
          top: const BorderSide(color: Colors.transparent),
        ),
      );
}

class LineChartSample extends StatefulWidget {
  final bool isShowingMonthly;
  const LineChartSample({super.key, required this.isShowingMonthly});

  @override
  State<StatefulWidget> createState() => LineChartSampleState();
}

class LineChartSampleState extends State<LineChartSample> {




  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1.23,
      child: Stack(
        children: <Widget>[
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
             
               SizedBox(height: 37.h),
              Expanded(
                child: Padding(
                  padding:  EdgeInsets.only(right: 16.0.w, left: 6.0.w),
                  child: CustomLineChart(isShowingMainData: widget.isShowingMonthly),
                ),
              ),
               SizedBox(height: 10.h),
            ],
          ),
          // Positioned(
          //   right: 10.w,
          //   top: 10.h,
          //   child: IconButton(
          //     icon: Icon(
          //       Icons.refresh,
          //       color: Colors.blueAccent.withOpacity(isShowingMainData ? 1.0 : 0.5),
          //     ),
          //     onPressed: () {
          //       setState(() {
          //         isShowingMainData = !isShowingMainData; // Toggle between monthly and weekly
          //       });
          //     },
          //   ),
          // )
        ],
      ),
    );
  }
}
