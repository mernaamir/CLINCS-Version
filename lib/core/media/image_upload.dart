import 'dart:typed_data';

/// A selected image before the server assigns a URL.
typedef ImageUpload = ({String name, Uint8List bytes, String? mimeType});
