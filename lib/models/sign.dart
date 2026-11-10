class Sign {
  const Sign({
    required this.id,
    required this.gloss,
    required this.words,
    required this.frames,
    required this.verified,
  });

  factory Sign.fromJson(String id, Map<String, dynamic> json) {
    return Sign(
      id: id,
      gloss: json['gloss'] as String? ?? id,
      words: (json['words'] as List<dynamic>? ?? const [])
          .map((w) => (w as String).toLowerCase())
          .toList(),
      frames: json['frames'] as List<dynamic>,
      verified: json['verified'] as bool? ?? false,
    );
  }

  final String id;
  final String gloss;
  final List<String> words;
  final List<dynamic> frames;
  final bool verified;

  int get durationMs => (frames.last as Map<String, dynamic>)['ms'] as int;

  Map<String, dynamic> toPlayable() => {'frames': frames};
}
