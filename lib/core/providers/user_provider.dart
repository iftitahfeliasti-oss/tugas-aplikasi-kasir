import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/user_service.dart';
import '../models/user_model.dart';

final userServiceProvider = Provider<UserService>((ref) => UserService());

final usersProvider = StreamProvider<List<UserModel>>((ref) {
  return ref.watch(userServiceProvider).getUsers();
});

final cashiersProvider = StreamProvider<List<UserModel>>((ref) {
  return ref.watch(userServiceProvider).getCashiers();
});

final userByIdProvider = FutureProvider.family<UserModel?, String>((ref, id) async {
  return await ref.watch(userServiceProvider).getUserById(id);
});
