import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as shelf_io;
import '../mixins/mixins.dart';
import '../utils/utils.dart';

class HttpServerPage extends StatefulWidget {
  const HttpServerPage({super.key});

  @override
  State<StatefulWidget> createState() => _HttpServer();
}

class _HttpServer extends State<HttpServerPage> with LogMixin {
  final TextEditingController portController = TextEditingController(
    text: '8000',
  );
  HttpServer? server;
  bool serverRunning = false;

  void addLogMessage(String text, [LogLevel level = LogLevel.normal]) {
    addLog(text, level);
    scrollToBottom();
    setState(() {});
  }

  void startServer() async {
    switch (checkPort(portController.text)) {
      case (int port, String? err):
        {
          if (err != null) {
            setState(() {
              addLogMessage(err, LogLevel.danger);
            });
            return;
          }
          server = await shelf_io.serve(requestHandler, '0.0.0.0', port);
          setState(() {
            serverRunning = true;
          });
          addLogMessage("服务启动成功...", LogLevel.success);
        }
    }
  }

  Future<Response> requestHandler(Request request) async {
    addLogMessage("${request.method}: ${request.url}", LogLevel.info);
    String payload = await request.readAsString();
    addLogMessage("收到消息: $payload", LogLevel.success);
    return Response(200);
  }

  void stopServer() {
    server?.close(force: true);
  }

  @override
  void dispose() {
    stopServer();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Http服务端')),
      body: Column(
        children: <Widget>[
          Container(
            padding: EdgeInsets.all(8.0),
            child: Row(
              spacing: 8.0,
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Text(serverRunning ? '服务运行中...' : '服务未运行'),
                SizedBox(
                  width: 160,
                  child: TextField(
                    controller: portController,
                    readOnly: serverRunning,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      hintText: '输入端口号',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                TextButton(
                  onPressed: serverRunning
                      ? () {
                          stopServer();
                          addLogMessage("服务已停止");
                          setState(() {
                            serverRunning = false;
                          });
                        }
                      : startServer,
                  style: TextButton.styleFrom(
                    backgroundColor: serverRunning
                        ? Colors.red
                        : Theme.of(context).primaryColor,
                    foregroundColor: Colors.white,
                    enabledMouseCursor: SystemMouseCursors.click,
                    disabledMouseCursor: SystemMouseCursors.forbidden,
                  ),
                  child: Text(serverRunning ? '停止服务' : '启动服务'),
                ),
              ],
            ),
          ),
          Expanded(child: super.logList),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        mouseCursor: SystemMouseCursors.click,
        child: Icon(Icons.delete_outline),
        onPressed: () {
          clearLogs();
          setState(() {});
        },
      ),
    );
  }
}
