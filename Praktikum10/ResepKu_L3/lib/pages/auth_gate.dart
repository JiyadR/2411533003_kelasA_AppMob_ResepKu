import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:resepku_l3/pages/home_page.dart';
import 'package:resepku_l3/pages/login_page.dart';
import 'package:resepku_l3/providers/favorite_provider.dart';
import 'package:resepku_l3/services/auth_service.dart';

/// Menentukan halaman pertama berdasarkan status login.
/// Tidak ada Navigator.push: saat status berubah, StreamBuilder
/// melakukan build ulang dan menampilkan halaman yang sesuai.
class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  // Stream dibuat SEKALI di initState, sama seperti Future pada P11
  late final Stream<String?> _authStream;

  // Email terakhir yang sudah dimuat favoritnya (Latihan 3).
  String? _lastEmail;

  @override
  void initState() {
    super.initState();
    _authStream = context.read<AuthService>().authStateChanges();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<String?>(
      stream: _authStream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        final email = snapshot.data;
        // Latihan 3: favorit mengikuti akun. Di main, favorit hanya dimuat
        // sekali sebelum login, jadi saat akun yang login berubah, favorit
        // dimuat ulang dari Firestore. Tanpa ini, favorit akun sebelumnya
        // tetap tampil setelah ganti akun pada HP yang sama.
        if (email != _lastEmail) {
          _lastEmail = email;
          if (email != null) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) context.read<FavoriteProvider>().load();
            });
          }
        }
        return email == null ? const LoginPage() : const HomePage();
      },
    );
  }
}
