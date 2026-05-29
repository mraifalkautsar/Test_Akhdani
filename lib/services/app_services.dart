import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'api_backend.dart';
import 'auth_service.dart';
import 'reimburse_repository.dart';
import 'sync_service.dart';

class AppServices {
  const AppServices({
    required this.authService,
    required this.reimburseRepository,
    required this.syncService,
  });

  final AuthService authService;
  final ReimburseRepository reimburseRepository;
  final SyncService syncService;

  static Future<AppServices> create() async {
    final prefs = await SharedPreferences.getInstance();
    final backend = ApiBackend();
    final repository = ReimburseRepository(prefs);
    final syncService = SyncService(
      connectivity: Connectivity(),
      backend: backend,
      repository: repository,
    );

    syncService.start();

    return AppServices(
      authService: AuthService(backend),
      reimburseRepository: repository,
      syncService: syncService,
    );
  }
}
