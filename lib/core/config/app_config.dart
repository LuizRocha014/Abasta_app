/// Global runtime configuration.
abstract final class AppConfig {
  /// Base URL of the Abasta REST API (`Abasta.Api`).
  ///
  /// Default aponta para `10.0.2.2` (host da máquina visto de dentro do
  /// emulador Android) na porta do `launchSettings` da API. Em iOS simulator
  /// use `http://localhost:5003`; em device físico, o IP da máquina. Pode
  /// sobrescrever com `--dart-define=ABASTA_API_BASE_URL=...`.
  static const String apiBaseUrl = String.fromEnvironment(
    'ABASTA_API_BASE_URL',
    defaultValue: 'http://192.168.15.15:5003',
  );

  /// Quando true, os repositórios usam os datasources mock em memória.
  /// Agora o padrão é `false` — o app fala com a API real. Para voltar ao
  /// modo offline/demo: `--dart-define=ABASTA_USE_MOCK=true`.
  static const bool useMockData = bool.fromEnvironment(
    'ABASTA_USE_MOCK',
    defaultValue: false,
  );

  /// Latência artificial dos datasources mock (só no modo demo).
  static const Duration mockLatency = Duration(milliseconds: 450);
}
