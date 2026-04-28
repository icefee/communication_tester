part of 'mixins.dart';

void setTimeout(
  VoidCallback callback, {
  Duration duration = const Duration(milliseconds: 200),
}) {
  Future.delayed(duration, callback);
}

mixin class LogMixin {
  List<LogMessage> logs = [];

  final ScrollController scrollController = ScrollController();

  void addLog(String text, [LogLevel level = LogLevel.normal]) {
    if (logs.length > 400) {
      logs.removeAt(0);
    }
    logs.add(
      LogMessage(
        text: '[${DateTime.now().toString().substring(0, 19)}]>$text',
        color: logColor[level]!,
      ),
    );
  }

  void clearLogs() {
    logs = [];
  }

  void scrollToBottom() {
    setTimeout(() {
      scrollController.animateTo(
        scrollController.position.maxScrollExtent,
        duration: Duration(milliseconds: 100),
        curve: Curves.ease,
      );
    });
  }

  Widget get logList => Container(
    color: Colors.black,
    padding: EdgeInsets.all(8.0),
    child: ListView(
      controller: scrollController,
      children: logs
          .map(
            (log) => Container(
              padding: EdgeInsets.all(4),
              margin: EdgeInsets.symmetric(vertical: 4),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [log.color, Colors.transparent],
                  transform: GradientRotation(1),
                ),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(log.text, style: TextStyle(color: Colors.white)),
            ),
          )
          .toList(),
    ),
  );
}
