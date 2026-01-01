import 'dart:io';
import '../models/tool_status.dart';

class SystemChecker {

  Future<ToolStatus> checkCommand(
      String name,
      String command,
      List<String> args,
      ToolCategory category,
      ) async {
    try {
      final result = await Process.run(
        command,
        args,
        runInShell: true,
      );

      // ✅ Installed only if exitCode == 0
      if (result.exitCode == 0) {
        final output = result.stdout.toString().trim();

        return ToolStatus(
          name: name,
          isInstalled: true,
          message: output.isNotEmpty ? output : "Installed",
          category: category,
        );
      }

      // ❌ Command failed (not in PATH / not installed)
      final error = result.stderr.toString().trim();

      return ToolStatus(
        name: name,
        isInstalled: false,
        message: error.isNotEmpty
            ? error
            : "$name not found in PATH. Install and restart system.",
        category: category,
      );
    } catch (e) {
      return ToolStatus(
        name: name,
        isInstalled: false,
        message: "$name not installed or not accessible from PATH.",
        category: category,
      );
    }
  }
  Future<ToolStatus> checkAndroidStudio() async {
    const path = "C:\\Program Files\\Android\\Android Studio";
    if (Directory(path).existsSync()) {
      return ToolStatus(
        name: "Android Studio",
        isInstalled: true,
        message: "Installed at $path",
        category: ToolCategory.mobile, // 👈
      );
    }
    return ToolStatus(
      name: "Android Studio",
      isInstalled: false,
      message: "Not found in Program Files",
      category: ToolCategory.mobile,
    );
  }
  Future<ToolStatus> checkAndroidSDK() async {
    final env = Platform.environment;

    if (env.containsKey('ANDROID_HOME')) {
      return ToolStatus(
        name: "Android SDK",
        isInstalled: true,
        message: "SDK found via ANDROID_HOME: ${env['ANDROID_HOME']}",
        category: ToolCategory.mobile,
      );
    }

    final user = env['USERNAME'];
    final paths = [
      "C:\\Users\\$user\\AppData\\Local\\Android\\Sdk",
      "D:\\Android\\Sdk",
    ];

    for (final path in paths) {
      if (Directory(path).existsSync()) {
        return ToolStatus(
          name: "Android SDK",
          isInstalled: true,
          message: "SDK found at $path",
          category: ToolCategory.mobile,
        );
      }
    }

    return ToolStatus(
      name: "Android SDK",
      isInstalled: false,
      message: "SDK not found (ANDROID_HOME not set)",
      category: ToolCategory.mobile,
    );
  }

  Future<ToolStatus> checkVisualStudio() async {
    const path = "C:\\Program Files\\Microsoft Visual Studio";
    if (Directory(path).existsSync()) {
      return ToolStatus(
        name: "Visual Studio",
        isInstalled: true,
        message: "Visual Studio detected",
        category: ToolCategory.system,
      );
    }
    return ToolStatus(
      name: "Visual Studio",
      isInstalled: false,
      message: "Visual Studio not installed",
      category: ToolCategory.system,
    );
  }

  Future<List<ToolStatus>> runChecks() async {
    return [
      // 🔵 Backend
      await checkCommand("Java", "java", ["--version"], ToolCategory.backend),
      await checkCommand("Python", "python", ["--version"], ToolCategory.backend),
      await checkCommand("Go", "go", ["version"], ToolCategory.backend),
      await checkCommand("Rust", "rustc", ["--version"], ToolCategory.backend),
      await checkCommand(".NET SDK", "dotnet", ["--version"], ToolCategory.backend),

      // 🟣 Frontend
      await checkCommand("Node.js", "node", ["--version"], ToolCategory.frontend),
      await checkCommand("npm", "npm", ["--version"], ToolCategory.frontend),

      // 🟢 Mobile
      await checkCommand("Flutter", "flutter", ["--version"], ToolCategory.mobile),
      await checkAndroidStudio(),
      await checkAndroidSDK(),

      // ⚙️ System
      await checkCommand("Git", "git", ["--version"], ToolCategory.system),
      await checkCommand("GCC Compiler", "gcc", ["--version"], ToolCategory.system),
      await checkVisualStudio(),
    ];
  }
}