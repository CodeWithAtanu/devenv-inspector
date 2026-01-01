class ToolFixGuide {
  final String tool;
  final String verifyCommand;
  final String installCommand;

  const ToolFixGuide({
    required this.tool,
    required this.verifyCommand,
    required this.installCommand,
  });
}

const toolFixGuides = {
  "Rust": ToolFixGuide(
    tool: "Rust",
    installCommand: "winget install -e --id Rustlang.Rust",
    verifyCommand: "rustc --version",
  ),

  "Go": ToolFixGuide(
    tool: "Go",
    installCommand: "winget install -e --id GoLang.Go",
    verifyCommand: "go version",
  ),

  ".NET SDK": ToolFixGuide(
    tool: ".NET SDK",
    installCommand: "winget install -e --id Microsoft.DotNet.SDK.8",
    verifyCommand: "dotnet --version",
  ),
};