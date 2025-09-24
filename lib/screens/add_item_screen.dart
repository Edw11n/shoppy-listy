import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

/// Pantalla para agregar un nuevo producto a la lista de compras.
class AddItemScreen extends StatefulWidget {
  const AddItemScreen({super.key});

  @override
  State<AddItemScreen> createState() => _AddItemScreenState();
}

class _AddItemScreenState extends State<AddItemScreen> {
  // Controladores para los campos de texto
  final nameCtrl = TextEditingController();
  final qtyCtrl = TextEditingController();
  final customUnitCtrl = TextEditingController();

  // Unidad seleccionada en el dropdown
  String? selectedUnit;

  // Unidades de medida predefinidas
  final List<String> predefinedUnits = [
    "Unidades",
    "Kilos",
    "Gramos",
    "Litros",
    "Mililitros",
    "Paquetes",
    "Cajas",
  ];

  /// Guarda el producto en Firestore.
  /// Si la unidad seleccionada es "Otro", toma el valor del campo adicional.
  Future<void> saveItem() async {
    final user = FirebaseAuth.instance.currentUser;

    // Si selecciona "Otro", usamos lo que escribió en el campo adicional
    final unit = (selectedUnit == "Otro")
        ? customUnitCtrl.text.trim()
        : selectedUnit ?? "";

    await FirebaseFirestore.instance.collection("shoppingLists").add({
      "userId": user!.uid,
      "itemName": nameCtrl.text.trim(),
      "quantity": int.tryParse(qtyCtrl.text) ?? 1,
      "unit": unit, // Guardamos la unidad seleccionada o personalizada
      "isDone": false,
      "createdAt": DateTime.now(),
    });

    // Regresa a la pantalla anterior
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Agregar Producto")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Campo para el nombre del producto
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(
                labelText: "Nombre del producto",
              ),
            ),
            // Campo para la cantidad
            TextField(
              controller: qtyCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: "Cantidad"),
            ),
            const SizedBox(height: 16),

            // Dropdown para seleccionar la unidad de medida
            DropdownButtonFormField<String>(
              value: selectedUnit,
              decoration: const InputDecoration(labelText: "Unidad de medida"),
              items: [
                ...predefinedUnits.map(
                  (u) => DropdownMenuItem(value: u, child: Text(u)),
                ),
                const DropdownMenuItem(
                  value: "Otro",
                  child: Text("Otro (especificar)"),
                ),
              ],
              onChanged: (value) {
                setState(() {
                  selectedUnit = value;
                });
              },
            ),

            // Campo adicional si escoge "Otro" como unidad
            if (selectedUnit == "Otro")
              TextField(
                controller: customUnitCtrl,
                decoration: const InputDecoration(
                  labelText: "Especificar unidad",
                ),
              ),

            const SizedBox(height: 20),
            // Botón para guardar el producto
            ElevatedButton(onPressed: saveItem, child: const Text("Guardar")),
          ],
        ),
      ),
    );
  }
}
