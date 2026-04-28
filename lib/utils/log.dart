part of 'utils.dart';

enum LogLevel { normal, success, info, danger }

Map<LogLevel, Color> logColor = {
  LogLevel.normal: Colors.white12,
  LogLevel.success: Colors.green,
  LogLevel.info: Colors.blue,
  LogLevel.danger: Colors.red,
};

class LogMessage {
  String text;
  Color color;
  LogMessage({required this.text, this.color = Colors.white12});
}
