import 'dart:convert';
import 'package:http/http.dart' as http;
import 'update_info.dart';

class UpdateService {
  static const String _latestReleaseUrl =
      'https://api.github.com/repos/CodeWithAtanu/devenv-inspector/releases/latest';

  static Future<UpdateInfo?> checkForUpdate() async {
    final response = await http.get(Uri.parse(_latestReleaseUrl));

    if (response.statusCode != 200) return null;

    final data = jsonDecode(response.body);

    final notes = (data['body'] ?? '').toString();

    return UpdateInfo(
      version: data['tag_name'].replaceFirst('v', ''),
      downloadUrl: data['assets'][0]['browser_download_url'],
      notes: notes,
      mandatory: notes.toLowerCase().contains('[mandatory]'),
    );
  }
}