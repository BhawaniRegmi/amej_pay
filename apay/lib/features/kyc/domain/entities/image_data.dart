class ImageData {
  final String path;
  final String? fileName;
  final DateTime? capturedAt;

  const ImageData({
    required this.path,
    this.fileName,
    this.capturedAt,
  });

  ImageData copyWith({
    String? path,
    String? fileName,
    DateTime? capturedAt,
  }) {
    return ImageData(
      path: path ?? this.path,
      fileName: fileName ?? this.fileName,
      capturedAt: capturedAt ?? this.capturedAt,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ImageData && other.path == path;
  }

  @override
  int get hashCode => path.hashCode;
}