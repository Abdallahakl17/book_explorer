// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:book_explorer/core/di/app_module.dart' as _i73;
import 'package:book_explorer/core/localization/locale_cubit.dart' as _i778;
import 'package:book_explorer/features/books/data/datasources/book_local_data_source.dart'
    as _i440;
import 'package:book_explorer/features/books/data/datasources/book_remote_data_source.dart'
    as _i423;
import 'package:book_explorer/features/books/data/repositories/book_repository_impl.dart'
    as _i521;
import 'package:book_explorer/features/books/domain/repositories/book_repository.dart'
    as _i801;
import 'package:book_explorer/features/books/domain/usecases/get_book_details.dart'
    as _i535;
import 'package:book_explorer/features/books/domain/usecases/get_last_query.dart'
    as _i688;
import 'package:book_explorer/features/books/domain/usecases/search_books.dart'
    as _i63;
import 'package:book_explorer/features/books/presentation/cubit/book_details_cubit.dart'
    as _i190;
import 'package:book_explorer/features/books/presentation/cubit/search_cubit.dart'
    as _i544;
import 'package:dio/dio.dart' as _i361;
import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;
import 'package:shared_preferences/shared_preferences.dart' as _i460;

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  Future<_i174.GetIt> init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) async {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    final appModule = _$AppModule();
    await gh.factoryAsync<_i460.SharedPreferences>(
      () => appModule.sharedPreferences,
      preResolve: true,
    );
    gh.lazySingleton<_i361.Dio>(() => appModule.dio);
    gh.lazySingleton<_i440.BookLocalDataSource>(
      () => _i440.BookLocalDataSourceImpl(gh<_i460.SharedPreferences>()),
    );
    gh.lazySingleton<_i423.BookRemoteDataSource>(
      () => _i423.BookRemoteDataSourceImpl(gh<_i361.Dio>()),
    );
    gh.lazySingleton<_i801.BookRepository>(
      () => _i521.BookRepositoryImpl(
        gh<_i423.BookRemoteDataSource>(),
        gh<_i440.BookLocalDataSource>(),
      ),
    );
    gh.factory<_i778.LocaleCubit>(
      () => _i778.LocaleCubit(gh<_i460.SharedPreferences>()),
    );
    gh.factory<_i535.GetBookDetails>(
      () => _i535.GetBookDetails(gh<_i801.BookRepository>()),
    );
    gh.factory<_i688.GetLastQuery>(
      () => _i688.GetLastQuery(gh<_i801.BookRepository>()),
    );
    gh.factory<_i63.SearchBooks>(
      () => _i63.SearchBooks(gh<_i801.BookRepository>()),
    );
    gh.factory<_i544.SearchCubit>(
      () => _i544.SearchCubit(gh<_i63.SearchBooks>(), gh<_i688.GetLastQuery>()),
    );
    gh.factory<_i190.BookDetailsCubit>(
      () => _i190.BookDetailsCubit(gh<_i535.GetBookDetails>()),
    );
    return this;
  }
}

class _$AppModule extends _i73.AppModule {}
