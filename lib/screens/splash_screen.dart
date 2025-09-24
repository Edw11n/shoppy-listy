import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'login_screen.dart';
import 'home_screen.dart';

/// Pantalla de presentación (splash) que decide si mostrar Home o Login
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Escucha los cambios de autenticación del usuario
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        // Muestra indicador de carga mientras se verifica el estado
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        // Si el usuario está autenticado, muestra HomeScreen
        if (snapshot.hasData) {
          return const HomeScreen();
        }
        // Si no está autenticado, muestra LoginScreen
        return const LoginScreen();
      },
    );
  }
}
