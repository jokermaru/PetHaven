import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../data/datasources/local/token_storage_service.dart';
import '../../data/datasources/remote/auth_api_service.dart';
import '../../data/datasources/remote/chat_api_service.dart';
import '../../data/datasources/remote/chat_realtime_service.dart';
import '../../data/datasources/remote/organization_api_service.dart';
import '../../data/datasources/remote/pet_api_service.dart';
import '../../data/datasources/remote/post_api_service.dart';
import 'api_client.dart';

part 'network_provider.g.dart';

@Riverpod(keepAlive: true)
TokenStorageService tokenStorage(Ref ref) => const TokenStorageService();

@Riverpod(keepAlive: true)
ApiClient apiClient(Ref ref) =>
    ApiClient(tokenStorage: ref.watch(tokenStorageProvider));

@Riverpod(keepAlive: true)
AuthApiService authApiService(Ref ref) =>
    AuthApiService(ref.watch(apiClientProvider));

@Riverpod(keepAlive: true)
OrganizationApiService organizationApiService(Ref ref) =>
    OrganizationApiService(ref.watch(apiClientProvider));

@Riverpod(keepAlive: true)
PetApiService petApiService(Ref ref) =>
    PetApiService(ref.watch(apiClientProvider));

@Riverpod(keepAlive: true)
PostApiService postApiService(Ref ref) =>
    PostApiService(ref.watch(apiClientProvider));

@Riverpod(keepAlive: true)
ChatApiService chatApiService(Ref ref) =>
    ChatApiService(ref.watch(apiClientProvider));

@Riverpod(keepAlive: true)
ChatRealtimeService chatRealtimeService(Ref ref) =>
    ChatRealtimeService(tokenStorage: ref.watch(tokenStorageProvider));
