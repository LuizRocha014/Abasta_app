import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../network/api_client.dart';

/// Shared [ApiClient] (single Dio instance + auth token) injected into every
/// remote datasource.
final apiClientProvider = Provider<ApiClient>((ref) => ApiClient());
