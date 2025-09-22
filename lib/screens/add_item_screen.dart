import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AddItemScreen extends StatefulWidget {
  const AddItemScreen({super.key});

  @override
  State<AddItemScreen> createState() => _AddItemScreenState();
}

class _AddItemScreenState extends State<AddItemScreen> {
  final nameCtrl = TextEditingController();
  final qtyCtrl = TextEditingController();
  final customUnitCtrl = TextEditingController();

  String? selectedUnit;

  final List<String> predefinedUnits = [
    "Unidades",
    "Kilos",
    "Gramos",
    "Litros",
    "Mililitros",
    "Paquetes",
    "Cajas",
  ];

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
      "unit": unit, // <-- ahora guardamos la unidad
      "isDone": false,
      "createdAt": DateTime.now(),
    });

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
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(
                labelText: "Nombre del producto",
              ),
            ),
            TextField(
              controller: qtyCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: "Cantidad"),
            ),
            const SizedBox(height: 16),

            // Dropdown de unidades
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

            // Campo adicional si escoge "Otro"
            if (selectedUnit == "Otro")
              TextField(
                controller: customUnitCtrl,
                decoration: const InputDecoration(
                  labelText: "Especificar unidad",
                ),
              ),

            const SizedBox(height: 20),
            ElevatedButton(onPressed: saveItem, child: const Text("Guardar")),
          ],
        ),
      ),
    );
  }
}
