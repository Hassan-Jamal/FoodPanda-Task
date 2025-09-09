import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:food_panda/repositories/auth_repository.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository();
});

final authStateProvider = StreamProvider((ref) {
  return ref.watch(authRepositoryProvider).authStateChanges;
});

final currentUserProvider = FutureProvider((ref) {
  return ref.watch(authRepositoryProvider).getCurrentUserProfile();
});
