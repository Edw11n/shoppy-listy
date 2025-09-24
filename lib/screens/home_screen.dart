import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'add_item_screen.dart';
import 'profile_screen.dart';

/// Pantalla principal que muestra la lista de compras del usuario.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  // Nombre de la colección en Firestore
  static const String collectionName = 'shoppingLists';

  @override
  Widget build(BuildContext context) {
    // Obtiene el usuario autenticado actual
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      // Si no hay usuario autenticado, muestra un mensaje
      return const Scaffold(
        body: Center(child: Text('Usuario no autenticado')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Lista de Compras"),
        actions: [
          // Botón para ir al perfil del usuario
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ProfileScreen()),
              );
            },
          ),
        ],
      ),
      // StreamBuilder para escuchar los cambios en la colección de productos
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection(collectionName)
            .where("userId", isEqualTo: user.uid)
            .orderBy("createdAt", descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          // Muestra un indicador de carga mientras se obtienen los datos
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          // Muestra un mensaje si ocurre un error
          if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          }
          // Muestra un mensaje si no hay productos
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text("No hay productos aún"));
          }

          final items = snapshot.data!.docs;

          // Lista de productos con separación entre cada uno
          return ListView.separated(
            itemCount: items.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final doc = items[index];
              final data = doc.data() as Map<String, dynamic>;
              final bool isDone = (data['isDone'] ?? false) as bool;
              final String itemName = (data['itemName'] ?? '').toString();
              final quantity = data['quantity'] ?? '';
              final unit = (data['unit'] ?? '').toString();

              // Widget para eliminar el producto deslizando
              return Dismissible(
                key: Key(doc.id),
                direction: DismissDirection.endToStart,
                background: Container(
                  color: Colors.red,
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 16),
                  child: const Icon(Icons.delete, color: Colors.white),
                ),
                // Diálogo de confirmación antes de eliminar
                confirmDismiss: (direction) async {
                  return await showDialog<bool>(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text('Confirmar eliminación'),
                          content: Text('Eliminar "$itemName"?'),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.of(context).pop(false),
                              child: const Text('Cancelar'),
                            ),
                            TextButton(
                              onPressed: () => Navigator.of(context).pop(true),
                              child: const Text('Eliminar'),
                            ),
                          ],
                        ),
                      ) ??
                      false;
                },
                // Elimina el producto de Firestore
                onDismissed: (_) async {
                  try {
                    await FirebaseFirestore.instance
                        .collection(collectionName)
                        .doc(doc.id)
                        .delete();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Producto eliminado')),
                    );
                  } catch (e) {
                    debugPrint('Error al borrar: $e');
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Error borrando: $e')),
                    );
                  }
                },
                // Muestra la información del producto
                child: ListTile(
                  title: Text(itemName),
                  subtitle: Text(
                    unit.isNotEmpty
                        ? "Cantidad: $quantity $unit"
                        : "Cantidad: $quantity",
                  ),
                  // Checkbox para marcar como comprado/no comprado
                  trailing: Checkbox(
                    value: isDone,
                    onChanged: (bool? val) async {
                      try {
                        await FirebaseFirestore.instance
                            .collection(collectionName)
                            .doc(doc.id)
                            .update({"isDone": val ?? false});
                      } catch (e) {
                        debugPrint('Error actualizando isDone: $e');
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Error actualizando: $e')),
                        );
                      }
                    },
                  ),
                ),
              );
            },
          );
        },
      ),
      // Botón flotante para agregar un nuevo producto
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddItemScreen()),
          );
        },
      ),
    );
  }
}
