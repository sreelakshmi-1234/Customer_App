import 'package:flutter/material.dart';
import 'package:get/get.dart';

class LoaderWidget extends StatelessWidget {
  final Color? color;

  const LoaderWidget({super.key, this.color});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: CircularProgressIndicator(
        color: color ?? themeAccentSolid(context),
      ),
    );
  }
}

Color themeAccentSolid(BuildContext context) {
  return Theme.of(context).textTheme.labelSmall?.color ??
      themeAccentSolid(context);
}

Future<T?>? navigateWithIosSlideGet<T>(
  Widget page, {
  bool opaque = false,
  String routeName = '',
}) {
  routeName = page.runtimeType.toString();
  return Get.to<T>(
    () => page,
    opaque: opaque,
    routeName: routeName,
    transition: Transition.rightToLeft,
    duration: const Duration(milliseconds: 300),
    curve: Curves.easeInOut,
  );
}

Map<String, String> parseAppointmentDate(String dateString) {
  if (dateString.isEmpty) {
    return {'day': '', 'month': '', 'year': ''};
  }
  try {
    final parts = dateString.split('-');
    if (parts.length == 3) {
      return {'day': parts[0], 'month': parts[1], 'year': parts[2]};
    }
  } catch (e) {
    print('Error parsing date: $e');
  }
  return {'day': '', 'month': '', 'year': ''};
}

String formatDate(DateTime date) {
  const weekdays = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];
  const months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  final weekday = weekdays[date.weekday - 1];
  final day = date.day;
  final month = months[date.month - 1];
  final year = date.year;

  return '$weekday, $day $month $year';
}
