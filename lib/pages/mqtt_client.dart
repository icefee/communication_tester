import 'package:flutter/material.dart';
import 'package:mqtt_client/mqtt_client.dart';
import 'package:mqtt_client/mqtt_server_client.dart';
import '../mixins/mixins.dart';
import '../utils/utils.dart';

enum MqttVersion { v31, v311 }

class MqttManager {
  MqttManager({
    required this.version,
    required this.ip,
    required this.port,
    required this.username,
    required this.password,
  });

  final MqttVersion version;
  final String ip;
  final int port;
  final String username;
  final String password;
  MqttServerClient? client;

  Future<(MqttServerClient, String?)> connect() async {
    MqttServerClient c = MqttServerClient(ip, '');
    client = c;
    if (version == MqttVersion.v311) {
      c.setProtocolV311();
    }
    c.port = port;
    c.keepAlivePeriod = 20;
    c.connectTimeoutPeriod = 2000;
    final connMess = MqttConnectMessage()
        .withClientIdentifier('client-id-u238')
        .startClean();
    c.connectionMessage = connMess;
    try {
      await c.connect(username, password);
      return (c, null);
    } on Exception catch (e) {
      c.disconnect();
      return (c, '$e');
    }
  }

  void disconnect() {
    client?.disconnect();
  }
}

class MqttClientPage extends StatefulWidget {
  const MqttClientPage({super.key});

  @override
  State<StatefulWidget> createState() => _MqttClient();
}

class _MqttClient extends State<MqttClientPage> with LogMixin {
  MqttVersion version = MqttVersion.v31;
  TextEditingController ipController = TextEditingController(text: '127.0.0.1');
  TextEditingController portController = TextEditingController(text: '1883');
  String username = '';
  String password = '';
  MqttManager? mqttManager;

  MqttConnectionState state = MqttConnectionState.disconnected;

  bool get active =>
      state == MqttConnectionState.connected ||
      state == MqttConnectionState.connecting;

  void addLogMessage(String text, [LogLevel level = LogLevel.normal]) {
    addLog(text, level);
    scrollToBottom();
    setState(() {});
  }

  void connect() async {
    final String ip = ipController.text;
    final int port = int.parse(portController.text);
    mqttManager = MqttManager(
      version: version,
      ip: ip,
      port: port,
      username: username,
      password: password,
    );
    setState(() {
      state = MqttConnectionState.connecting;
    });
    final String address = "mqtt://$ip:$port";
    addLogMessage("开始连接到: $address", LogLevel.info);
    switch (await mqttManager?.connect()) {
      case (MqttServerClient client, String? err):
        {
          if (err != null) {
            setState(() {
              state = MqttConnectionState.faulted;
            });
            addLogMessage(err, LogLevel.danger);
            return;
          }
          setState(() {
            state = MqttConnectionState.connected;
          });
          addLogMessage("成功连接到MQTT服务器: $address", LogLevel.success);
          client.subscribe("#", MqttQos.atLeastOnce);
          client.updates?.listen((List<MqttReceivedMessage<MqttMessage?>>? c) {
            final recMess = c![0].payload as MqttPublishMessage;
            final topic = c[0].topic;
            final payload = MqttPublishPayload.bytesToStringAsString(
              recMess.payload.message,
            );
            addLogMessage('[$topic] $payload', LogLevel.success);
          });
        }
    }
  }

  void disconnect() {
    setState(() {
      state = MqttConnectionState.disconnected;
    });
    addLogMessage("连接已断开", LogLevel.danger);
    disposeConnect();
  }

  void disposeConnect() {
    mqttManager?.disconnect();
  }

  @override
  void dispose() {
    disposeConnect();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Mqtt客户端')),
      body: Column(
        children: <Widget>[
          Container(
            padding: EdgeInsets.all(8.0),
            child: Row(
              spacing: 8.0,
              children: <Widget>[
                DropdownMenu<MqttVersion>(
                  dropdownMenuEntries: <DropdownMenuEntry<MqttVersion>>[
                    DropdownMenuEntry(value: MqttVersion.v31, label: 'v3.1'),
                    DropdownMenuEntry(value: MqttVersion.v311, label: 'v3.1.1'),
                  ],
                  initialSelection: version,
                  onSelected: (value) {
                    setState(() {
                      version = value ?? MqttVersion.v311;
                    });
                  },
                  label: Text('版本'),
                  width: 120,
                ),
                Expanded(
                  child: TextField(
                    readOnly: active,
                    controller: ipController,
                    decoration: InputDecoration(
                      label: Text('IP'),
                      hintText: '输入IP',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                SizedBox(
                  width: 100,
                  child: TextField(
                    readOnly: active,
                    controller: portController,
                    decoration: InputDecoration(
                      label: Text('端口'),
                      hintText: '输入端口',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                SizedBox(
                  width: 150,
                  child: TextField(
                    readOnly: active,
                    decoration: InputDecoration(
                      label: Text('用户名'),
                      hintText: '输入用户名',
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (value) {
                      username = value;
                    },
                  ),
                ),
                SizedBox(
                  width: 150,
                  child: TextField(
                    readOnly: active,
                    decoration: InputDecoration(
                      label: Text('密码'),
                      hintText: '输入密码',
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (value) {
                      password = value;
                    },
                  ),
                ),
                TextButton(
                  onPressed: switch (state) {
                    MqttConnectionState.connecting => null,
                    MqttConnectionState.connected => disconnect,
                    _ => connect,
                  },
                  style: TextButton.styleFrom(
                    backgroundColor: state == MqttConnectionState.connected
                        ? Colors.red
                        : Theme.of(context).primaryColor,
                    foregroundColor: Colors.white,
                    disabledForegroundColor: Colors.white38,
                    enabledMouseCursor: SystemMouseCursors.click,
                    disabledMouseCursor: SystemMouseCursors.forbidden,
                  ),
                  child: Text(switch (state) {
                    MqttConnectionState.connecting => '连接中',
                    MqttConnectionState.connected => '断开',
                    _ => '连接',
                  }),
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
