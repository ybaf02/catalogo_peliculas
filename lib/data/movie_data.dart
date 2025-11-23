class Movie {
  final String id;
  final String title;
  final String director;
  final int? year;
  final String genre;
  final String synopsis;
  final String imageUrl;

  Movie({
    required this.id,
    required this.title,
    required this.director,
    this.year,
    required this.genre,
    required this.synopsis,
    required this.imageUrl,
  });

  factory Movie.fromMap(Map<String, dynamic> map, String id) {
    int? parsedYear;
    if (map['ano'] != null) {
      parsedYear = map['ano'] is int
          ? map['ano']
          : int.tryParse(map['ano'].toString());
    }

    return Movie(
      id: id,
      title: map['titulo'] ?? '',
      director: map['director'] ?? '',
      year: parsedYear,
      genre: map['genero'] ?? '',
      synopsis: map['sipnosis'] ?? '',
      imageUrl: map['imagen'] ?? '',
    );
  }
}


