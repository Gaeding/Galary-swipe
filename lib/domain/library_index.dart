import 'dart:typed_data';

import 'media_ref.dart';

// Every photo/video as id + size + flags + album. Around 2 MB for 50k items,
// real metadata is only loaded for what's on screen.
class LibraryIndex {
  LibraryIndex(this.refs, {this.albumNames = const {}});

  factory LibraryIndex.fromColumns({
    required Int64List ids,
    required Int64List sizes,
    required Uint8List flags,
    Int64List? albums,
    Int64List? added,
    Map<int, String> albumNames = const {},
  }) {
    var count = [ids.length, sizes.length, flags.length].reduce((a, b) => a < b ? a : b);
    if (albums != null && albums.length < count) count = albums.length;
    if (added != null && added.length < count) count = added.length;
    return LibraryIndex(
      List<MediaRef>.generate(
        count,
        (i) => MediaRef(
          id: ids[i],
          sizeBytes: sizes[i],
          flags: flags[i],
          albumId: albums?[i] ?? 0,
          addedAt: added?[i] ?? 0,
        ),
        growable: false,
      ),
      albumNames: albumNames,
    );
  }

  static final empty = LibraryIndex(const []);

  final List<MediaRef> refs;

  // albumId -> name
  final Map<int, String> albumNames;

  int get length => refs.length;
  bool get isEmpty => refs.isEmpty;
}
