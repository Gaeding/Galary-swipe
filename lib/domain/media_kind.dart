enum MediaKind {
  photo,
  video;

  String get noun => this == photo ? 'photo' : 'video';
}
