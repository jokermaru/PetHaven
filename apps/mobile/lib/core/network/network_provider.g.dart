// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'network_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(tokenStorage)
final tokenStorageProvider = TokenStorageProvider._();

final class TokenStorageProvider
    extends
        $FunctionalProvider<
          TokenStorageService,
          TokenStorageService,
          TokenStorageService
        >
    with $Provider<TokenStorageService> {
  TokenStorageProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'tokenStorageProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$tokenStorageHash();

  @$internal
  @override
  $ProviderElement<TokenStorageService> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  TokenStorageService create(Ref ref) {
    return tokenStorage(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TokenStorageService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<TokenStorageService>(value),
    );
  }
}

String _$tokenStorageHash() => r'e35e5c67a766a8923c0a37260f1656bdbfc20170';

@ProviderFor(apiClient)
final apiClientProvider = ApiClientProvider._();

final class ApiClientProvider
    extends $FunctionalProvider<ApiClient, ApiClient, ApiClient>
    with $Provider<ApiClient> {
  ApiClientProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'apiClientProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$apiClientHash();

  @$internal
  @override
  $ProviderElement<ApiClient> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ApiClient create(Ref ref) {
    return apiClient(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ApiClient value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ApiClient>(value),
    );
  }
}

String _$apiClientHash() => r'f2533016aa578ef11457961ee4d142576074788f';

@ProviderFor(authApiService)
final authApiServiceProvider = AuthApiServiceProvider._();

final class AuthApiServiceProvider
    extends $FunctionalProvider<AuthApiService, AuthApiService, AuthApiService>
    with $Provider<AuthApiService> {
  AuthApiServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'authApiServiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$authApiServiceHash();

  @$internal
  @override
  $ProviderElement<AuthApiService> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AuthApiService create(Ref ref) {
    return authApiService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AuthApiService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AuthApiService>(value),
    );
  }
}

String _$authApiServiceHash() => r'a3f81402a9de033add0786acf50dc6c19a7933a5';

@ProviderFor(organizationApiService)
final organizationApiServiceProvider = OrganizationApiServiceProvider._();

final class OrganizationApiServiceProvider
    extends
        $FunctionalProvider<
          OrganizationApiService,
          OrganizationApiService,
          OrganizationApiService
        >
    with $Provider<OrganizationApiService> {
  OrganizationApiServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'organizationApiServiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$organizationApiServiceHash();

  @$internal
  @override
  $ProviderElement<OrganizationApiService> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  OrganizationApiService create(Ref ref) {
    return organizationApiService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(OrganizationApiService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<OrganizationApiService>(value),
    );
  }
}

String _$organizationApiServiceHash() =>
    r'3898f1d5267bba11dc10c73a2c9a5393c82c9743';

@ProviderFor(petApiService)
final petApiServiceProvider = PetApiServiceProvider._();

final class PetApiServiceProvider
    extends $FunctionalProvider<PetApiService, PetApiService, PetApiService>
    with $Provider<PetApiService> {
  PetApiServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'petApiServiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$petApiServiceHash();

  @$internal
  @override
  $ProviderElement<PetApiService> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  PetApiService create(Ref ref) {
    return petApiService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PetApiService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PetApiService>(value),
    );
  }
}

String _$petApiServiceHash() => r'eb48011c6748e681f411baeea8c75a9fa51d716f';

@ProviderFor(postApiService)
final postApiServiceProvider = PostApiServiceProvider._();

final class PostApiServiceProvider
    extends $FunctionalProvider<PostApiService, PostApiService, PostApiService>
    with $Provider<PostApiService> {
  PostApiServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'postApiServiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$postApiServiceHash();

  @$internal
  @override
  $ProviderElement<PostApiService> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  PostApiService create(Ref ref) {
    return postApiService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PostApiService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PostApiService>(value),
    );
  }
}

String _$postApiServiceHash() => r'bcd8db2115155bb6996f632b77648f852afcfccc';

@ProviderFor(chatApiService)
final chatApiServiceProvider = ChatApiServiceProvider._();

final class ChatApiServiceProvider
    extends $FunctionalProvider<ChatApiService, ChatApiService, ChatApiService>
    with $Provider<ChatApiService> {
  ChatApiServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'chatApiServiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$chatApiServiceHash();

  @$internal
  @override
  $ProviderElement<ChatApiService> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ChatApiService create(Ref ref) {
    return chatApiService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ChatApiService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ChatApiService>(value),
    );
  }
}

String _$chatApiServiceHash() => r'cfa3965147c3c9d2132fc8a804c734bf9c54f38f';

@ProviderFor(chatRealtimeService)
final chatRealtimeServiceProvider = ChatRealtimeServiceProvider._();

final class ChatRealtimeServiceProvider
    extends
        $FunctionalProvider<
          ChatRealtimeService,
          ChatRealtimeService,
          ChatRealtimeService
        >
    with $Provider<ChatRealtimeService> {
  ChatRealtimeServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'chatRealtimeServiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$chatRealtimeServiceHash();

  @$internal
  @override
  $ProviderElement<ChatRealtimeService> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ChatRealtimeService create(Ref ref) {
    return chatRealtimeService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ChatRealtimeService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ChatRealtimeService>(value),
    );
  }
}

String _$chatRealtimeServiceHash() =>
    r'b94fdef32a47c5e147ceab41d2dcf6b73a518c60';
