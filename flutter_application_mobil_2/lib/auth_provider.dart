import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'injection.dart';
import 'auth_repository.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) => getIt<AuthRepository>());

final authStateProvider = StreamProvider<User?>((ref) {
  return FirebaseAuth.instance.authStateChanges();
});

final signInProvider = FutureProvider.family<UserCredential, Map<String, String>>((ref, credentials) async {
  final authRepository = ref.read(authRepositoryProvider);
  final result = await authRepository.signIn(credentials['email']!, credentials['password']!);
  return result.fold(
    (failure) => throw Exception(failure.toString()),
    (userCredential) => userCredential,
  );
});

final signUpProvider = FutureProvider.family<UserCredential, Map<String, String>>((ref, credentials) async {
  final authRepository = ref.read(authRepositoryProvider);
  final result = await authRepository.signUp(credentials['email']!, credentials['password']!);
  return result.fold(
    (failure) => throw Exception(failure.toString()),
    (userCredential) => userCredential,
  );
});

final signOutProvider = FutureProvider<void>((ref) async {
  final authRepository = ref.read(authRepositoryProvider);
  final result = await authRepository.signOut();
  return result.fold(
    (failure) => throw Exception(failure.toString()),
    (success) => success,
  );
});