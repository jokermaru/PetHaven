import '../../entities/user.dart';
import '../../repositories/auth_repository.dart';
import '../../../core/utils/result.dart';

class RegisterUseCase {
  const RegisterUseCase(this._repository);

  final AuthRepository _repository;

  Future<Result<({User user, String token})>> call({
    required String name,
    required String username,
    required List<String> personas,
    required String email,
    required String password,
    required String passwordConfirmation,
    String? dateOfBirth,
  }) => _repository.register(
    name: name,
    username: username,
    personas: personas,
    email: email,
    password: password,
    passwordConfirmation: passwordConfirmation,
    dateOfBirth: dateOfBirth,
  );
}
