import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/movie.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  final movies = FirebaseFirestore.instance.collection('movies');

  final title = TextEditingController();
  final year = TextEditingController();
  final director = TextEditingController();
  final genre = TextEditingController();
  final synopsis = TextEditingController();
  final image = TextEditingController();

  String? editingId;

  @override
  void dispose() {
    title.dispose();
    year.dispose();
    director.dispose();
    genre.dispose();
    synopsis.dispose();
    image.dispose();
    super.dispose();
  }

  void clearFields() {
    title.clear();
    year.clear();
    director.clear();
    genre.clear();
    synopsis.clear();
    image.clear();
    editingId = null;
    setState(() {});
  }

  Future<void> saveMovie() async {
    final parsedYear = int.tryParse(year.text.trim());

    final data = {
      'titulo': title.text.trim(),
      'ano': parsedYear,
      'director': director.text.trim(),
      'genero': genre.text.trim(),
      'sinopsis': synopsis.text.trim(),
      'imagen': image.text.trim(),
    };

    if (editingId == null) {
      await movies.add(data);
    } else {
      await movies.doc(editingId).update(data);
    }

    clearFields();
  }

  void editMovie(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    editingId = doc.id;
    title.text = data['titulo'] ?? '';
    year.text = data['ano']?.toString() ?? '';
    director.text = data['director'] ?? '';
    genre.text = data['genero'] ?? '';
    synopsis.text = data['sinopsis'] ?? '';
    image.text = data['imagen'] ?? '';

    setState(() {});
  }

  Future<void> deleteMovie(String id) async {
    await movies.doc(id).delete();
  }

  Widget input(String label, TextEditingController c,
      {bool number = false, bool multiline = false}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      child: TextField(
        controller: c,
        maxLines: multiline ? 3 : 1,
        keyboardType: number ? TextInputType.number : TextInputType.text,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(fontSize: 13),
          contentPadding:
          const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Administrar Películas'),
        backgroundColor: const Color(0xFFB0BEC5),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // FORMULARIO CENTRADO
            Container(
              width: 400,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    "Ingreso de datos de película",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  input("Título", title),
                  input("Año", year, number: true),
                  input("Director", director),
                  input("Género (opcional)", genre),
                  input("Sinopsis", synopsis, multiline: true),
                  input("URL Imagen", image),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 40,
                    child: ElevatedButton(
                      onPressed: saveMovie,
                      child: Text(
                        editingId == null ? "Agregar Película" : "Guardar Cambios",
                      ),
                    ),
                  ),
                  if (editingId != null)
                    TextButton(
                        onPressed: clearFields,
                        child: const Text("Cancelar edición"))
                ],
              ),
            ),

            const SizedBox(height: 20),
            const Text("Películas registradas",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),

            StreamBuilder<QuerySnapshot>(
              stream: movies.snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const CircularProgressIndicator();

                final docs = snapshot.data!.docs;

                if (docs.isEmpty) {
                  return const Text("No hay películas registradas.");
                }

                return ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final doc = docs[index];
                    final data = doc.data() as Map<String, dynamic>;

                    return Card(
                      child: ListTile(
                        leading: data['imagen'] != null && data['imagen'] != ''
                            ? Image.network(
                          data['imagen'],
                          width: 55,
                          fit: BoxFit.cover,
                          errorBuilder: (c, e, s) =>
                          const Icon(Icons.error),
                        )
                            : const Icon(Icons.image_not_supported, size: 55),
                        title: Text(data['titulo'] ?? 'Sin título'),
                        subtitle: Text(
                          "${data['ano'] ?? '?'} - ${data['genero'] ?? 'Sin género'}",
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                                onPressed: () => editMovie(doc),
                                icon: const Icon(Icons.edit, color: Colors.blue)),
                            IconButton(
                                onPressed: () => deleteMovie(doc.id),
                                icon: const Icon(Icons.delete, color: Colors.red)),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}







