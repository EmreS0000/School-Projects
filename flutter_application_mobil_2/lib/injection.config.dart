// dart format width=80
// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:cloud_firestore/cloud_firestore.dart' as _i974;
import 'package:firebase_auth/firebase_auth.dart' as _i59;
import 'package:firebase_storage/firebase_storage.dart' as _i457;
import 'package:flutter_application_mobil_2/auth_repository.dart' as _i602;
import 'package:flutter_application_mobil_2/i_place_repository.dart' as _i473;
import 'package:flutter_application_mobil_2/place_repository_impl.dart'
    as _i521;
import 'package:flutter_application_mobil_2/sqlite_helper.dart' as _i422;
import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  _i174.GetIt init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    gh.lazySingleton<_i602.AuthRepository>(
      () => _i602.FirebaseAuthRepository(gh<_i59.FirebaseAuth>()),
    );
    gh.lazySingleton<_i473.IPlaceRepository>(
      () => _i521.PlaceRepositoryImpl(
        gh<_i974.FirebaseFirestore>(),
        gh<_i457.FirebaseStorage>(),
        gh<_i422.SQLiteHelper>(),
      ),
    );
    return this;
  }
}
