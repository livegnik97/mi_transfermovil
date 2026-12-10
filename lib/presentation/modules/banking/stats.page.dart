import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:mi_transfermovil/core/constants/mock/transactions_mock.dart';
import 'package:mi_transfermovil/core/theme/banking_colors.dart';
import 'package:mi_transfermovil/presentation/widgets/banking/banking_app_bar.dart';

//* Stats: balance, ingresos/gastos, gráfico y transacciones (diseño mock)
class StatsPage extends StatefulWidget {
  const StatsPage({super.key});

  @override
  State<StatsPage> createState() => _StatsPageState();
}

class _StatsPageState extends State<StatsPage> {
  int selectedTab = 0; //* 0 = Ingresos, 1 = Gastos

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Scaffold(
      backgroundColor: BankingColors.bgColor(context),
      appBar: bankingAppBar(
        title: 'Estadísticas',
        implyLeading: false,
        context: context,
        hasAction: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(15),
        children: <Widget>[
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(15),
              color: BankingColors.accentColor2(context),
              border: Border.all(color: BankingColors.accentColor(context)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.fromLTRB(20, 15, 20, 5),
                  child: Text(
                    'Balance total',
                    style: TextStyle(
                      color: BankingColors.subTextColor(context),
                    ),
                  ),
                ),
                Divider(
                  color: BankingColors.dividerColor(context),
                  thickness: 2,
                ),
                Container(
                  padding: const EdgeInsets.fromLTRB(20, 25, 20, 30),
                  child: Text(
                    r'$20,000.00 USD',
                    style: TextStyle(
                      color: BankingColors.titleColor(context),
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Gap(20),
          InkWell(
            onTap: () => setState(() => selectedTab = 1),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: BankingColors.accentColor2(context),
                borderRadius: BorderRadius.circular(100),
                border: Border.all(color: BankingColors.accentColor(context)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    alignment: Alignment.center,
                    width: size.width * 0.44,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(100),
                      color: selectedTab == 0
                          ? BankingColors.headerColor(context)
                          : Colors.transparent,
                    ),
                    child: const Text(
                      'Ingresos',
                      style: TextStyle(color: Colors.white, fontSize: 18),
                    ),
                  ),
                  InkWell(
                    onTap: () => setState(() => selectedTab = 1),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      alignment: Alignment.center,
                      width: size.width * 0.44,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(100),
                        color: selectedTab == 1
                            ? BankingColors.headerColor(context)
                            : Colors.transparent,
                      ),
                      child: Text(
                        'Gastos',
                        style: TextStyle(
                          color: selectedTab == 1
                              ? Colors.white
                              : BankingColors.titleColor(context),
                          fontSize: 17,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const Gap(20),
          Container(
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.all(Radius.circular(20)),
              border: Border.all(color: BankingColors.accentColor(context)),
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.fromLTRB(22, 22, 22, 0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: BankingColors.iconColor(context),
                            child: const Icon(
                              Icons.show_chart_rounded,
                              color: Colors.orange,
                            ),
                          ),
                          const Gap(6),
                          CircleAvatar(
                            backgroundColor: BankingColors.iconColor(context),
                            child: Icon(
                              CupertinoIcons.eye_slash_fill,
                              color: BankingColors.titleColor(context),
                              size: 17,
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(50),
                          color: BankingColors.cardColor2(context),
                        ),
                        child: Row(
                          children: [
                            const Text(
                              'Esta semana',
                              style: TextStyle(color: Colors.white),
                            ),
                            const Gap(8),
                            Icon(
                              CupertinoIcons.chevron_down,
                              color: Colors.white.withValues(alpha: 0.8),
                              size: 17,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                AspectRatio(
                  aspectRatio: 1.70,
                  child: LineChart(mainData()),
                ),
              ],
            ),
          ),
          const Gap(40),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Transacciones',
                style: TextStyle(
                  color: BankingColors.titleColor(context),
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Row(
                children: [
                  Text(
                    'Ver todo',
                    style: TextStyle(
                      color: BankingColors.titleColor(context),
                      fontSize: 16,
                    ),
                  ),
                  const Gap(3),
                  Transform.rotate(
                    angle: math.pi,
                    child: Icon(
                      Icons.keyboard_backspace_rounded,
                      color: BankingColors.titleColor(context),
                      size: 18,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const Gap(20),
          MediaQuery.removePadding(
            removeTop: true,
            context: context,
            child: ListView.builder(
              shrinkWrap: true,
              physics: const BouncingScrollPhysics(),
              itemCount: transactionsMock.length,
              itemBuilder: (c, i) {
                final trs = transactionsMock[i];
                return ListTile(
                  isThreeLine: true,
                  minLeadingWidth: 10,
                  minVerticalPadding: 20,
                  contentPadding: const EdgeInsets.all(0),
                  leading: Container(
                    width: 40,
                    height: 40,
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: BankingColors.accentColor(context),
                      boxShadow: [
                        BoxShadow(
                          offset: const Offset(0, 1),
                          color: Colors.white.withValues(alpha: 0.1),
                          blurRadius: 2,
                          spreadRadius: 1,
                        ),
                      ],
                      image: i == 0
                          ? null
                          : DecorationImage(
                              image: AssetImage(trs['avatar'] as String),
                              fit: BoxFit.cover,
                            ),
                      shape: BoxShape.circle,
                    ),
                    child: i == 0
                        ? Icon(
                            trs['icon'] as IconData,
                            color: const Color(0xFFFF736C),
                            size: 20,
                          )
                        : const SizedBox(),
                  ),
                  title: Text(
                    trs['name'] as String,
                    style: TextStyle(
                      color: BankingColors.textColor(context),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  subtitle: Text(
                    trs['date'] as String,
                    style: TextStyle(
                      color: BankingColors.subTextColor(context),
                    ),
                  ),
                  trailing: Text(
                    trs['amount'] as String,
                    style: TextStyle(
                      fontSize: 17,
                      color: BankingColors.textColor(context),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  LineChartData mainData() {
    final Color chartColor = BankingColors.selectedItemColor(context);
    return LineChartData(
      gridData: const FlGridData(show: false),
      titlesData: FlTitlesData(
        show: true,
        rightTitles: const AxisTitles(
          sideTitles: SideTitles(showTitles: false),
        ),
        topTitles: const AxisTitles(
          sideTitles: SideTitles(showTitles: false),
        ),
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 40,
            interval: 1.1,
            getTitlesWidget: (value, meta) {
              switch (value.toInt()) {
                case 1:
                  return _dayLabel('L');
                case 2:
                  return _dayLabel('M');
                case 3:
                  return _dayLabel('M');
                case 4:
                  return _dayLabel('J');
                case 5:
                  return _dayLabel('V');
                case 6:
                  return _dayLabel('S');
                case 7:
                  return _dayLabel('D');
              }
              return const SizedBox.shrink();
            },
          ),
        ),
        leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
      ),
      borderData: FlBorderData(show: false),
      minX: 0,
      maxX: 9,
      minY: 0,
      maxY: 6,
      lineBarsData: [
        LineChartBarData(
          spots: const [
            FlSpot(0, 3),
            FlSpot(1.5, 3),
            FlSpot(3.5, 5),
            FlSpot(5, 3),
            FlSpot(6.5, 4),
            FlSpot(8, 2.8),
            FlSpot(9, 3),
          ],
          isCurved: true,
          color: chartColor,
          barWidth: 2.5,
          isStrokeCapRound: true,
          dotData: const FlDotData(show: false),
          belowBarData: BarAreaData(
            show: true,
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                chartColor.withValues(alpha: 0.05),
                chartColor,
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _dayLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Text(text, style: const TextStyle(color: Colors.grey, fontSize: 17)),
    );
  }
}
