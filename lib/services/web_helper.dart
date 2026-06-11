// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;
import 'dart:async';
import 'dart:convert';

Future<String> webPost(
  String url,
  Map<String, dynamic> body,
) async {
  final completer = Completer<String>();

  final xhr = html.HttpRequest();
  xhr.open('POST', url);
  xhr.setRequestHeader('Content-Type', 'text/plain');

  // Gunakan Completer agar benar-benar menunggu response selesai
  xhr.onLoad.listen((_) {
    if (xhr.status == 200 || xhr.status == 302) {
      completer.complete(xhr.responseText ?? '{}');
    } else {
      completer.complete('{"status":"error","message":"HTTP ${xhr.status}"}');
    }
  });

  xhr.onError.listen((_) {
    completer.complete('{"status":"error","message":"XHR request failed"}');
  });

  xhr.onTimeout.listen((_) {
    completer.complete('{"status":"error","message":"Request timeout"}');
  });

  xhr.send(jsonEncode(body));

  return completer.future;
}