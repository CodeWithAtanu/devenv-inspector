import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../services/update_info.dart';

class UpdateDialog extends StatelessWidget {
  final UpdateInfo updateInfo;

  const UpdateDialog({
    super.key,
    required this.updateInfo,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Update ${updateInfo.version} available'),
      content: SingleChildScrollView(
        child: Text(updateInfo.notes),
      ),
      actions: [
        // ✅ Show "Later" ONLY if update is NOT mandatory
        if (!updateInfo.mandatory)
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Later'),
          ),

        ElevatedButton(
          onPressed: () async {
            final uri = Uri.parse(updateInfo.downloadUrl);
            if (await canLaunchUrl(uri)) {
              await launchUrl(uri, mode: LaunchMode.externalApplication);
            }
          },
          child: const Text('Update Now'),
        ),
      ],
    );
  }
}