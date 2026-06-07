// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pet_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(petRepository)
final petRepositoryProvider = PetRepositoryProvider._();

final class PetRepositoryProvider
    extends $FunctionalProvider<PetRepository, PetRepository, PetRepository>
    with $Provider<PetRepository> {
  PetRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'petRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$petRepositoryHash();

  @$internal
  @override
  $ProviderElement<PetRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  PetRepository create(Ref ref) {
    return petRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PetRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PetRepository>(value),
    );
  }
}

String _$petRepositoryHash() => r'61be7d00521d01977b3789062b3f6f19fa77509a';

@ProviderFor(pets)
final petsProvider = PetsProvider._();

final class PetsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Pet>>,
          List<Pet>,
          FutureOr<List<Pet>>
        >
    with $FutureModifier<List<Pet>>, $FutureProvider<List<Pet>> {
  PetsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'petsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$petsHash();

  @$internal
  @override
  $FutureProviderElement<List<Pet>> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<List<Pet>> create(Ref ref) {
    return pets(ref);
  }
}

String _$petsHash() => r'd567a8014fae4746a489123445c809446d7966d8';

@ProviderFor(petTypes)
final petTypesProvider = PetTypesProvider._();

final class PetTypesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<PetType>>,
          List<PetType>,
          FutureOr<List<PetType>>
        >
    with $FutureModifier<List<PetType>>, $FutureProvider<List<PetType>> {
  PetTypesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'petTypesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$petTypesHash();

  @$internal
  @override
  $FutureProviderElement<List<PetType>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<PetType>> create(Ref ref) {
    return petTypes(ref);
  }
}

String _$petTypesHash() => r'b5a73fba5d7362b21b336a702aee1816bf64795e';

@ProviderFor(pet)
final petProvider = PetFamily._();

final class PetProvider
    extends $FunctionalProvider<AsyncValue<Pet>, Pet, FutureOr<Pet>>
    with $FutureModifier<Pet>, $FutureProvider<Pet> {
  PetProvider._({required PetFamily super.from, required int super.argument})
    : super(
        retry: null,
        name: r'petProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$petHash();

  @override
  String toString() {
    return r'petProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<Pet> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<Pet> create(Ref ref) {
    final argument = this.argument as int;
    return pet(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is PetProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$petHash() => r'3417cf5f5730dc6c3f8a94e504796267b6c31f45';

final class PetFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<Pet>, int> {
  PetFamily._()
    : super(
        retry: null,
        name: r'petProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  PetProvider call(int id) => PetProvider._(argument: id, from: this);

  @override
  String toString() => r'petProvider';
}

@ProviderFor(PetMutations)
final petMutationsProvider = PetMutationsProvider._();

final class PetMutationsProvider
    extends $AsyncNotifierProvider<PetMutations, void> {
  PetMutationsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'petMutationsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$petMutationsHash();

  @$internal
  @override
  PetMutations create() => PetMutations();
}

String _$petMutationsHash() => r'c862602e008a44465a76b5441b42a9eb63569cfa';

abstract class _$PetMutations extends $AsyncNotifier<void> {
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
