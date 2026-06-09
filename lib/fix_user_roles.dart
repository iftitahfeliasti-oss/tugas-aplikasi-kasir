import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

/// Script helper untuk memperbaiki role user di Firestore
/// Jalankan ini jika ada user yang role-nya salah
class FixUserRoles {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Tampilkan semua user dan role mereka
  static Future<void> listAllUsers() async {
    print('=== DAFTAR SEMUA USER ===');
    final snapshot = await _firestore.collection('users').get();
    
    for (var doc in snapshot.docs) {
      final data = doc.data();
      print('');
      print('ID: ${doc.id}');
      print('Nama: ${data['name']}');
      print('Email: ${data['email']}');
      print('Role: ${data['role']}');
      print('Is Active: ${data['isActive']}');
      print('---');
    }
  }

  /// Update role user tertentu
  static Future<void> updateUserRole(String email, String newRole) async {
    // newRole harus 'admin' atau 'cashier'
    if (newRole != 'admin' && newRole != 'cashier') {
      print('Error: Role harus "admin" atau "cashier"');
      return;
    }

    try {
      // Cari user berdasarkan email
      final snapshot = await _firestore
          .collection('users')
          .where('email', isEqualTo: email)
          .get();

      if (snapshot.docs.isEmpty) {
        print('User dengan email $email tidak ditemukan');
        return;
      }

      final userDoc = snapshot.docs.first;
      
      // Update role
      await _firestore.collection('users').doc(userDoc.id).update({
        'role': newRole,
      });

      print('✓ Role user $email berhasil diubah menjadi $newRole');
      
      // Tampilkan data terbaru
      final updatedDoc = await _firestore.collection('users').doc(userDoc.id).get();
      final data = updatedDoc.data()!;
      print('');
      print('Data terbaru:');
      print('Nama: ${data['name']}');
      print('Email: ${data['email']}');
      print('Role: ${data['role']}');
    } catch (e) {
      print('Error: $e');
    }
  }

  /// Cek role user yang sedang login
  static Future<void> checkCurrentUserRole() async {
    final user = _auth.currentUser;
    if (user == null) {
      print('Tidak ada user yang login');
      return;
    }

    print('=== USER YANG SEDANG LOGIN ===');
    print('UID: ${user.uid}');
    print('Email: ${user.email}');
    
    final doc = await _firestore.collection('users').doc(user.uid).get();
    if (doc.exists) {
      final data = doc.data()!;
      print('Nama: ${data['name']}');
      print('Role di Firestore: ${data['role']}');
      print('Is Active: ${data['isActive']}');
    } else {
      print('Data user tidak ditemukan di Firestore!');
    }
  }

  /// Perbaiki semua user yang role-nya tidak valid
  static Future<void> fixInvalidRoles() async {
    print('=== MEMPERBAIKI ROLE YANG TIDAK VALID ===');
    final snapshot = await _firestore.collection('users').get();
    int fixed = 0;

    for (var doc in snapshot.docs) {
      final data = doc.data();
      final role = data['role'] as String?;

      // Jika role tidak valid, set default ke 'cashier'
      if (role != 'admin' && role != 'cashier') {
        print('Memperbaiki user: ${data['email']} (role: $role)');
        await _firestore.collection('users').doc(doc.id).update({
          'role': 'cashier',
        });
        fixed++;
      }
    }

    print('');
    print('✓ Selesai. $fixed user diperbaiki.');
  }
}

/// Widget untuk menjalankan fix dari UI
class FixUserRolesScreen extends StatefulWidget {
  const FixUserRolesScreen({super.key});

  @override
  State<FixUserRolesScreen> createState() => _FixUserRolesScreenState();
}

class _FixUserRolesScreenState extends State<FixUserRolesScreen> {
  String _log = '';
  bool _isLoading = false;

  void _addLog(String message) {
    setState(() {
      _log += '$message\n';
    });
  }

  Future<void> _runListAllUsers() async {
    setState(() {
      _isLoading = true;
      _log = '';
    });

    final snapshot = await FirebaseFirestore.instance.collection('users').get();
    
    _addLog('=== DAFTAR SEMUA USER ===\n');
    for (var doc in snapshot.docs) {
      final data = doc.data();
      _addLog('ID: ${doc.id}');
      _addLog('Nama: ${data['name']}');
      _addLog('Email: ${data['email']}');
      _addLog('Role: ${data['role']}');
      _addLog('Is Active: ${data['isActive']}');
      _addLog('---\n');
    }

    setState(() => _isLoading = false);
  }

  Future<void> _runCheckCurrentUser() async {
    setState(() {
      _isLoading = true;
      _log = '';
    });

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      _addLog('Tidak ada user yang login');
      setState(() => _isLoading = false);
      return;
    }

    _addLog('=== USER YANG SEDANG LOGIN ===');
    _addLog('UID: ${user.uid}');
    _addLog('Email: ${user.email}');
    
    final doc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
    if (doc.exists) {
      final data = doc.data()!;
      _addLog('Nama: ${data['name']}');
      _addLog('Role di Firestore: ${data['role']}');
      _addLog('Is Active: ${data['isActive']}');
      _addLog('Created At: ${data['createdAt']}');
    } else {
      _addLog('❌ Data user tidak ditemukan di Firestore!');
    }

    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Fix User Roles'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _isLoading ? null : _runCheckCurrentUser,
                    icon: const Icon(Icons.person_search),
                    label: const Text('Cek User Login Saat Ini'),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _isLoading ? null : _runListAllUsers,
                    icon: const Icon(Icons.list),
                    label: const Text('Tampilkan Semua User'),
                  ),
                ),
              ],
            ),
          ),
          const Divider(),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: SelectableText(
                      _log.isEmpty ? 'Tekan tombol di atas untuk memulai' : _log,
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 12,
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
