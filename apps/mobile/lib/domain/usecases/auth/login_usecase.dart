import '../../entities/user.dart';
import '../../repositories/auth_repository.dart';
import '../../../core/utils/result.dart';

class LoginUseCase {
  const LoginUseCase(this._repository);

  final AuthRepository _repository;

  Future<Result<({User user, String token})>> call({
    required String email,
    required String password,
  }) => _repository.login(email: email, password: password);
}
