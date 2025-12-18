import 'package:intl/intl.dart';

String formatDate(DateTime dt) {
  final df = DateFormat('yyyy-MM-dd HH:mm');
  return df.format(dt);
}

double round2(double v) {
  return double.parse(v.toStringAsFixed(2));
}
