class Movie {
  final String id;
  final String title;
  final String genre;
  final int? year;
  final String imageUrl;
  final String director;
  final String synopsis;

  Movie({
    required this.id,
    required this.title,
    required this.genre,
    this.year,
    required this.imageUrl,
    required this.director,
    required this.synopsis,
  });

  factory Movie.fromMap(Map<String, dynamic> data, String id) {
    return Movie(
      id: id,
      title: data['titulo'] ?? '',           // 🔹 'titulo' en Firebase
      genre: data['genero'] ?? 'Desconocido', // 🔹 'genero' en Firebase
      year: int.tryParse(data['ano']?.toString() ?? ''), // 🔹 'ano' en Firebase
      imageUrl: data['imagen'] ?? '',        // 🔹 'imagen' en Firebase
      director: data['director'] ?? 'Desconocido',
      synopsis: data['sinopsis'] ?? 'Sin sinopsis disponible',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'titulo': title,
      'genero': genre,
      'ano': year,
      'imagen': imageUrl,
      'director': director,
      'sinopsis': synopsis,
    };
  }
}















