import 'dart:io';

import 'package:dotenv/dotenv.dart';
import 'package:http/http.dart' as http;

void main() async {
  // 读取 .env：先找当前目录，再找上一层（仓库根).
  // 只把存在的文件交给 dotenv，避免它为缺失路径输出 "Load failed" 噪音。
  final candidates = ['.env', '../.env'].where((p) => File(p).existsSync()).toList();
  if (candidates.isEmpty) {
    print('.env not found (looked in . and ..)');
    return;
  }

  final env = DotEnv(includePlatformEnvironment: true)..load(candidates);
  final key = env['SENDKEY'] ?? '';

  if (key.isEmpty) {
    print('SENDKEY is not found in .env file');
    return;
  }

  final ret = await scSend('主人服务器宕机了 via dart', '第一行\n\n第二行', key);
  print(ret);
}

/// 按 SendKey 前缀解析推送入口（逻辑对齐 serverchan-sdk）：
///   scx-<uid>-<token>  → Server酱 Max   : https://<uid>.max.ft07.com/<key>.send
///   sctp<uid>t<token>  → Server酱³(SC3) : https://<uid>.push.ft07.com/send/<key>.send
///   其余（SCT…）        → Server酱Turbo : https://sctapi.ftqq.com/<key>.send
///
/// 注意：Max 的 key 区分大小写，不要做大小写转换。
String resolveUrl(String key) {
  final k = key.trim();

  if (k.startsWith('scx-')) {
    final match = RegExp(r'^scx-([1-9][0-9]{0,19})-(.+)$').firstMatch(k);
    if (match == null) {
      throw ArgumentError(
          'Invalid sendkey format for "scx-" (expected scx-<uid>-<token>).');
    }
    return 'https://${match.group(1)}.max.ft07.com/$k.send';
  }

  if (k.startsWith('sctp')) {
    final match = RegExp(r'^sctp(\d+)t').firstMatch(k);
    if (match == null) {
      throw ArgumentError('Invalid sendkey format for "sctp".');
    }
    return 'https://${match.group(1)}.push.ft07.com/send/$k.send';
  }

  return 'https://sctapi.ftqq.com/$k.send';
}

Future<String> scSend(String text, [String desp = '', String? key]) async {
  key = key ?? '[SENDKEY]';
  final url = resolveUrl(key);

  final request = http.MultipartRequest('POST', Uri.parse(url));
  request.fields['text'] = text;
  request.fields['desp'] = desp;

  final response = await request.send();
  final responseBody = await response.stream.bytesToString();

  return responseBody;
}
