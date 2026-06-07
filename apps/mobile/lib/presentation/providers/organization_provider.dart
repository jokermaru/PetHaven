import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../core/network/api_error_mapper.dart';
import '../../core/network/network_provider.dart';
import '../../core/utils/result.dart';
import '../../domain/entities/organization.dart';
import 'pet_provider.dart';
import 'post_provider.dart';

part 'organization_provider.g.dart';

@riverpod
Future<Organization?> currentOrganization(Ref ref) async {
  try {
    return await ref.watch(organizationApiServiceProvider).getCurrent();
  } on DioException catch (error) {
    throw mapDioException(error);
  }
}

@Riverpod(keepAlive: true)
class OrganizationMutations extends _$OrganizationMutations {
  @override
  FutureOr<void> build() {}

  Future<Result<Organization>> createOrganization(String name) async {
    state = const AsyncValue.loading();

    try {
      final organization = await ref
          .read(organizationApiServiceProvider)
          .createOrganization(name: name.trim());
      state = const AsyncValue.data(null);
      ref
        ..invalidate(currentOrganizationProvider)
        ..invalidate(postsProvider)
        ..invalidate(petsProvider);
      return Success(organization);
    } on DioException catch (error) {
      final failure = mapDioException(error);
      state = AsyncValue.error(failure, StackTrace.current);
      return Err(failure);
    }
  }
}
