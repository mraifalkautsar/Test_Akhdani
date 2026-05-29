import 'api_backend.dart';

class AuthService {
  const AuthService(this._backend);

  final ApiBackend _backend;

  Future<bool> login({required String username, required String password}) {
    return _backend.login(username: username, password: password);
  }
}
