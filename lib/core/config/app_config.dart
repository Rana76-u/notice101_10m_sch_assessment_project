class AppConfig {
  const AppConfig({this.enableDebugTools = true});

  final bool enableDebugTools;
}

const appConfig = AppConfig();
