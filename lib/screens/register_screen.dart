import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Pantalla para registrar un nuevo usuario con email y contraseña.
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  // Controladores para los campos de texto
  final emailCtrl = TextEditingController();
  final passCtrl = TextEditingController();

  /// Realiza el registro del usuario en Firebase Auth
  Future<void> register() async {
    try {
      await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: emailCtrl.text.trim(),
        password: passCtrl.text.trim(),
      );
      if (mounted) {
        Navigator.pop(context); // vuelve al login
      }
    } on FirebaseAuthException catch (e) {
      // Manejo de errores específicos de Firebase
      String msg;
      switch (e.code) {
        case 'weak-password':
          msg = "La contraseña es muy débil";
          break;
        case 'email-already-in-use':
          msg = "El correo ya está en uso";
          break;
        case 'invalid-email':
          msg = "El correo no es válido";
          break;
        default:
          msg = "Error: ${e.message}";
      }
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(msg)));
      }
    } catch (e) {
      // Manejo de errores inesperados
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Error inesperado: $e")));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Registrarse")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Campo para email
            TextField(
              controller: emailCtrl,
              decoration: const InputDecoration(labelText: "Email"),
            ),
            // Campo para contraseña
            TextField(
              controller: passCtrl,
              obscureText: true,
              decoration: const InputDecoration(labelText: "Contraseña"),
            ),
            const SizedBox(height: 20),
            // Botón para registrar
            ElevatedButton(onPressed: register, child: const Text("Registrar")),
          ],
        ),
      ),
    );
  }
}
