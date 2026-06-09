import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'core/providers/auth_provider.dart';

/// Screen untuk debug role detection
class DebugRoleScreen extends ConsumerWidget {
  const DebugRoleScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userDataAsync = ref.watch(currentUserDataProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Debug Role')),
      body: userDataAsync.when(
        data: (userData) {
          if (userData == null) {
            return const Center(child: Text('User tidak login'));
          }

          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Informasi User',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Divider(),
                        _InfoRow('ID', userData.id),
                        _InfoRow('Nama', userData.name),
                        _InfoRow('Email', userData.email),
                        _InfoRow('Role (enum)', userData.role.name),
                        _InfoRow('Role (display)', userData.role.displayName),
                        _InfoRow('Is Admin?', userData.isAdmin.toString()),
                        _InfoRow('Is Active?', userData.isActive.toString()),
                        _InfoRow('Created At', userData.createdAt.toString()),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  color: userData.isAdmin ? Colors.purple.shade50 : Colors.blue.shade50,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Icon(
                          userData.isAdmin 
                              ? Icons.admin_panel_settings_rounded 
                              : Icons.point_of_sale_rounded,
                          size: 48,
                          color: userData.isAdmin ? Colors.purple : Colors.blue,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          userData.isAdmin ? 'ADMIN' : 'KASIR',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: userData.isAdmin ? Colors.purple : Colors.blue,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () => context.push('/fix-roles'),
                    icon: const Icon(Icons.build_rounded),
                    label: const Text('Perbaiki Role User'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.all(16),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(child: Text('Error: $error')),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          const Text(': '),
          Expanded(
            child: Text(value),
          ),
        ],
      ),
    );
  }
}
