enum ToolCategory {
  frontend,
  backend,
  mobile,
  system,
}

class ToolStatus {
  final String name;
  final bool isInstalled;
  final String message;
  final ToolCategory category;
  final String? error;

  ToolStatus({
    required this.name,
    required this.isInstalled,
    required this.message,
    required this.category,
    this.error,
  });
}