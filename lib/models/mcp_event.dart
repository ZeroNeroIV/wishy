class McpLogEntry {
  const McpLogEntry({
    required this.timestamp,
    required this.method,
    required this.summary,
    this.agentName,
    this.isError = false,
  });

  final DateTime timestamp;
  final String method;
  final String summary;
  final String? agentName;
  final bool isError;
}

class McpServerStatus {
  const McpServerStatus({
    this.isRunning = false,
    this.host = '0.0.0.0',
    this.displayIp = '127.0.0.1',
    this.port = 8765,
    this.authToken,
    this.errorMessage,
    this.requestCount = 0,
  });

  final bool isRunning;
  final String host;
  final String displayIp;
  final int port;
  final String? authToken;
  final String? errorMessage;
  final int requestCount;

  String get mcpEndpointUrl => 'http://$displayIp:$port/mcp';
  String get sseEndpointUrl => 'http://$displayIp:$port/sse';

  McpServerStatus copyWith({
    bool? isRunning,
    String? host,
    String? displayIp,
    int? port,
    String? authToken,
    bool clearAuthToken = false,
    String? errorMessage,
    bool clearError = false,
    int? requestCount,
  }) {
    return McpServerStatus(
      isRunning: isRunning ?? this.isRunning,
      host: host ?? this.host,
      displayIp: displayIp ?? this.displayIp,
      port: port ?? this.port,
      authToken: clearAuthToken ? null : (authToken ?? this.authToken),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      requestCount: requestCount ?? this.requestCount,
    );
  }
}
