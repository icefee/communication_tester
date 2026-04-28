import 'dart:math';
import 'package:flutter/material.dart';
import '../pages/http_server.dart';
import '../pages/http_client.dart';
import '../pages/mqtt_client.dart';
import '../widgets/widgets.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _Home();
}

class _Home extends State<Home> {
  void toPage(Widget page) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (BuildContext context) => page),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade300,
      body: Container(
        padding: EdgeInsets.all(8.0),
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            double baseSize = 120;
            int cols = max(constraints.maxWidth ~/ baseSize, 1);
            double iconSize = constraints.maxWidth / cols / 2;
            return GridView.count(
              crossAxisCount: cols,
              crossAxisSpacing: 8.0,
              mainAxisSpacing: 8.0,
              children: <Widget>[
                AppIcon(
                  title: 'Http服务端',
                  icon: Icon(Icons.http, color: Colors.green, size: iconSize),
                  onTap: () => toPage(HttpServerPage()),
                ),
                AppIcon(
                  title: 'Http客户端',
                  icon: Icon(Icons.http, color: Colors.orange, size: iconSize),
                  onTap: () => toPage(HttpClientPage()),
                ),
                AppIcon(
                  title: 'Mqtt客户端',
                  icon: Icon(
                    Icons.device_hub,
                    color: Colors.cyan,
                    size: iconSize,
                  ),
                  onTap: () => toPage(MqttClientPage()),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
