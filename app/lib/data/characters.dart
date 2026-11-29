import 'dart:ui' show Color;

/// Los 53 personajes coleccionables, agrupados por género de cine.
/// Se desbloquean por orden jugando partidas: el primero a las 2 y uno más cada 3.
class CineGenre {
  final String key, es, en;
  final int colorValue;
  const CineGenre(this.key, this.es, this.en, this.colorValue);
  Color get color => Color(colorValue);
}

/// Color de marco de un género (por defecto, dorado).
Color genreColor(String key) =>
    cineGenres.where((g) => g.key == key).firstOrNull?.color ?? const Color(0xFFF2C14E);

class CineCharacter {
  final String genre, id, es, en;
  final int order; // posición en la secuencia de desbloqueo
  const CineCharacter(this.order, this.genre, this.id, this.es, this.en);

  String get asset => 'assets/characters/${genre}_$id.webp';
  int get gamesNeeded => 2 + 3 * order;
  bool unlockedWith(int games) => games >= gamesNeeded;
}

const cineGenres = <CineGenre>[
  CineGenre('80s', 'Años 80', 'The 80s', 0xFFFF5CA8),
  CineGenre('rodaje', 'Entre bastidores', 'Behind the scenes', 0xFFF2C14E),
  CineGenre('fantasia', 'Fantasía', 'Fantasy', 0xFF7B5CFF),
  CineGenre('terror', 'Terror clásico', 'Classic horror', 0xFF9B2D5E),
  CineGenre('negro', 'Cine negro', 'Film noir', 0xFFB8B8C4),
  CineGenre('scifi', 'Ciencia ficción', 'Sci-fi', 0xFF2DD4D4),
  CineGenre('aventura', 'Aventuras', 'Adventure', 0xFF2DB87A),
  CineGenre('musical', 'Musical y escena', 'Musical & stage', 0xFFE8963C),
  CineGenre('mudo', 'Cine mudo', 'Silent cinema', 0xFFD8CBB0),
  CineGenre('western', 'Western', 'Western', 0xFFC8702E),
];

const cineCharacters = <CineCharacter>[
  CineCharacter(0, '80s', 'sintetizador', 'El Teclista', 'The Keytarist'),
  CineCharacter(1, 'rodaje', 'director', 'El Director Visionario', 'The Visionary Director'),
  CineCharacter(2, 'fantasia', 'arquera', 'La Arquera del Bosque', 'The Forest Archer'),
  CineCharacter(3, 'terror', 'vampiro', 'El Conde Vampiro', 'The Vampire Count'),
  CineCharacter(4, 'negro', 'capo', 'El Capo', 'The Boss'),
  CineCharacter(5, 'scifi', 'androide', 'El Androide', 'The Android'),
  CineCharacter(6, 'aventura', 'corsaria', 'La Capitana Corsaria', 'The Corsair Captain'),
  CineCharacter(7, 'musical', 'claque', 'El Bailarín de Claqué', 'The Tap Dancer'),
  CineCharacter(8, 'mudo', 'vagabundo', 'El Vagabundo Cómico', 'The Comic Tramp'),
  CineCharacter(9, 'western', 'acordeonista', 'El Acordeonista', 'The Accordionist'),
  CineCharacter(10, '80s', 'arcade', 'La Reina del Arcade', 'The Arcade Queen'),
  CineCharacter(11, 'rodaje', 'doble', 'La Doble de Acción', 'The Stunt Double'),
  CineCharacter(12, 'fantasia', 'herrero', 'El Maestro Herrero', 'The Forge Master'),
  CineCharacter(13, 'terror', 'remiendos', 'La Doctora Remiendos', 'Doctor Patchwork'),
  CineCharacter(14, 'negro', 'cantante', 'La Cantante de Jazz', 'The Jazz Singer'),
  CineCharacter(15, 'scifi', 'ingeniera', 'La Ingeniera Espacial', 'The Space Engineer'),
  CineCharacter(16, 'aventura', 'lobomar', 'El Viejo Lobo de Mar', 'The Old Sea Dog'),
  CineCharacter(17, 'musical', 'bailarina', 'La Primera Bailarina', 'The Prima Ballerina'),
  CineCharacter(18, 'mudo', 'divamudo', 'La Diva del Mudo', 'The Silent Diva'),
  CineCharacter(19, 'western', 'saloon', 'La Cantante de Saloon', 'The Saloon Singer'),
  CineCharacter(20, '80s', 'aerobic', 'La Aeróbica', 'The Aerobics Star'),
  CineCharacter(21, 'rodaje', 'figurinista', 'La Figurinista', 'The Costume Designer'),
  CineCharacter(22, 'fantasia', 'sabio', 'El Sabio de las Estrellas', 'The Star Sage'),
  CineCharacter(23, 'terror', 'lobo', 'El Hombre Lobo', 'The Werewolf'),
  CineCharacter(24, 'negro', 'reportero', 'El Reportero del Flash', 'The Flashbulb Reporter'),
  CineCharacter(25, 'scifi', 'embajadora', 'La Embajadora Alienígena', 'The Alien Ambassador'),
  CineCharacter(26, 'aventura', 'espia', 'La Espía de Gala', 'The Gala Spy'),
  CineCharacter(27, 'musical', 'maga', 'La Maga de Escenario', 'The Stage Magician'),
  CineCharacter(28, 'mudo', 'proyeccionista', 'El Proyeccionista', 'The Projectionist'),
  CineCharacter(29, 'western', 'sheriff', 'La Sheriff Abuela', 'Granny Sheriff'),
  CineCharacter(30, '80s', 'rockero', 'El Rockero', 'The Rocker'),
  CineCharacter(31, 'rodaje', 'foley', 'La Artista de Foley', 'The Foley Artist'),
  CineCharacter(32, 'fantasia', 'caballero', 'El Caballero Dorado', 'The Gilded Knight'),
  CineCharacter(33, 'terror', 'novia', 'La Novia Fantasma', 'The Ghost Bride'),
  CineCharacter(34, 'negro', 'barman', 'El Barman', 'The Bartender'),
  CineCharacter(35, 'scifi', 'mecanico', 'El Mecánico Intergaláctico', 'The Galactic Mechanic'),
  CineCharacter(36, 'aventura', 'ronin', 'El Ronin Errante', 'The Ronin Wanderer'),
  CineCharacter(37, 'musical', 'ceremonias', 'El Maestro de Ceremonias', 'The Ringmaster'),
  CineCharacter(38, 'mudo', 'pianista', 'La Pianista de Sala', 'The Cinema Pianist'),
  CineCharacter(39, 'western', 'bandido', 'El Bandido Enmascarado', 'The Masked Bandit'),
  CineCharacter(40, '80s', 'videoclub', 'El Chico del Videoclub', 'The Video Store Kid'),
  CineCharacter(41, 'rodaje', 'critico', 'El Crítico de Cine', 'The Film Critic'),
  CineCharacter(42, 'fantasia', 'dragones', 'La Susurradora de Dragones', 'The Dragon Whisperer'),
  CineCharacter(43, 'terror', 'mayordomo', 'El Mayordomo Siniestro', 'The Sinister Butler'),
  CineCharacter(44, 'negro', 'telefonista', 'La Telefonista', 'The Switchboard Operator'),
  CineCharacter(45, 'scifi', 'viajera', 'La Viajera del Tiempo', 'The Time Traveler'),
  CineCharacter(46, 'aventura', 'kungfu', 'El Maestro de Kung Fu', 'The Kung Fu Master'),
  CineCharacter(47, 'musical', 'diva', 'La Diva de la Ópera', 'The Opera Diva'),
  CineCharacter(48, 'mudo', 'mimo', 'El Mimo', 'The Mime'),
  CineCharacter(49, 'western', 'buscador', 'El Buscador de Oro', 'The Gold Prospector'),
  CineCharacter(50, 'negro', 'detective', 'La Detective', 'The Detective'),
  CineCharacter(51, 'scifi', 'astronauta', 'El Astronauta', 'The Astronaut'),
  CineCharacter(52, 'aventura', 'documentalista', 'La Documentalista', 'The Field Filmmaker'),
];
