import 'package:flutter/material.dart';
import 'package:http/http.dart';

enum HttpMethod { get, post }

class HttpClientPage extends StatefulWidget {
  const HttpClientPage({super.key});

  @override
  State<StatefulWidget> createState() => _HttpClient();
}

class _HttpClient extends State<HttpClientPage> {
  HttpMethod method = HttpMethod.get;
  String url = '';
  String payload = '';
  bool dataPending = false;

  TextEditingController responseTextController = TextEditingController(
    text: '',
  );

  void sendRequest() async {
    setState(() {
      responseTextController.text = '';
      dataPending = true;
    });
    late Response response;
    Uri uri = Uri.parse(url);
    switch (method) {
      case HttpMethod.post:
        response = await post(uri, body: payload);
        break;
      default:
        response = await get(uri);
        break;
    }
    setState(() {
      responseTextController.text = response.body;
      dataPending = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Http客户端')),
      body: Column(
        children: <Widget>[
          Container(
            padding: EdgeInsets.all(8.0),
            child: Row(
              spacing: 8.0,
              children: <Widget>[
                DropdownMenu<HttpMethod>(
                  dropdownMenuEntries: <DropdownMenuEntry<HttpMethod>>[
                    DropdownMenuEntry(value: HttpMethod.get, label: 'GET'),
                    DropdownMenuEntry(value: HttpMethod.post, label: 'POST'),
                  ],
                  initialSelection: method,
                  onSelected: (value) {
                    setState(() {
                      method = value ?? HttpMethod.get;
                    });
                  },
                  width: 120,
                ),
                Expanded(
                  child: TextField(
                    readOnly: dataPending,
                    decoration: InputDecoration(
                      hintText: '输入地址',
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (value) {
                      url = value;
                    },
                  ),
                ),
                IconButton(
                  mouseCursor: dataPending
                      ? SystemMouseCursors.wait
                      : SystemMouseCursors.click,
                  onPressed: dataPending ? null : sendRequest,
                  icon: dataPending
                      ? SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(),
                        )
                      : Icon(Icons.send),
                  color: Theme.of(context).primaryColor,
                ),
              ],
            ),
          ),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 8.0),
            child: Container(
              color: (dataPending || method == HttpMethod.get)
                  ? Colors.grey.shade300
                  : Colors.white,
              child: TextField(
                readOnly: dataPending || method == HttpMethod.get,
                decoration: InputDecoration(
                  hintText: '输入消息体',
                  border: OutlineInputBorder(),
                ),
                minLines: 4,
                maxLines: null,
                onChanged: (value) {
                  payload = value;
                },
              ),
            ),
          ),
          Expanded(
            child: Container(
              padding: EdgeInsets.all(8.0),
              child: Container(
                color: Colors.grey.shade300,
                child: TextField(
                  controller: responseTextController,
                  readOnly: true,
                  decoration: InputDecoration(border: OutlineInputBorder()),
                  minLines: null,
                  maxLines: 100,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
