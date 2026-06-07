// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'organization_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(currentOrganization)
final currentOrganizationProvider = CurrentOrganizationProvider._();

final class CurrentOrganizationProvider
    extends
        $FunctionalProvider<
          AsyncValue<Organization?>,
          Organization?,
          FutureOr<Organization?>
        >
    with $FutureModifier<Organization?>, $FutureProvider<Organization?> {
  CurrentOrganizationProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'currentOrganizationProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$currentOrganizationHash();

  @$internal
  @override
  $FutureProviderElement<Organization?> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<Organization?> create(Ref ref) {
    return currentOrganization(ref);
  }
}

String _$currentOrganizationHash() =>
    r'ef1233bd6d5c5ea90f66464da78d02f39b43baa4';

@ProviderFor(OrganizationMutations)
final organizationMutationsProvider = OrganizationMutationsProvider._();

final class OrganizationMutationsProvider
    extends $AsyncNotifierProvider<OrganizationMutations, void> {
  OrganizationMutationsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'organizationMutationsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$organizationMutationsHash();

  @$internal
  @override
  OrganizationMutations create() => OrganizationMutations();
}

String _$organizationMutationsHash() =>
    r'5631f13b519403e537003d06f339e8a57955cc0b';

abstract class _$OrganizationMutations extends $AsyncNotifier<void> {
  FutureOr<void> build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<AsyncValue<void>, void>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<void>, void>,
              AsyncValue<void>,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}
