import 'exceptions.dart';
import 'local_document.dart';
import 'value_objects.dart';

class PreparedHouseholdFile {
  PreparedHouseholdFile({
    required this.id,
    required this.petId,
    required this.mimeType,
    required this.bytes,
    required this.kind,
  });
  final DocumentId id;
  final PetId petId;
  final MimeType mimeType;
  final List<int> bytes;
  final LocalDocKind kind;
  StorageBytes get size => StorageBytes(bytes.length);
}

abstract class HeicConverter {
  Future<List<int>> toJpeg(List<int> heicBytes);
}

class FakeHeicConverter implements HeicConverter {
  FakeHeicConverter({required this.jpegBytes});
  final List<int> jpegBytes;

  @override
  Future<List<int>> toJpeg(List<int> heicBytes) async {
    assert(heicBytes.isNotEmpty, 'pre: heic bytes');
    assert(jpegBytes.isNotEmpty, 'post: jpeg bytes');
    return List<int>.from(jpegBytes);
  }
}

class FailingHeicConverter implements HeicConverter {
  @override
  Future<List<int>> toJpeg(List<int> heicBytes) async {
    assert(heicBytes.isNotEmpty, 'pre: heic bytes');
    throw HeicConversionFailedException();
  }
}

class HouseholdDocumentWriteGate {
  void assertWritable({required bool archived}) {
    if (archived) throw ArchivedPetDocumentWriteException();
  }
}

/// Prepare upload bytes: MIME, HEIC→JPG, per-file cap. REQ-DOC-001 / REQ-DOC-006
class HouseholdDocumentUpload {
  HouseholdDocumentUpload({
    required this.maxFileSizeBytes,
    required this.heicConverter,
  });
  StorageBytes maxFileSizeBytes;
  final HeicConverter heicConverter;

  void applyMaxFileSizeBytes(StorageBytes next) {
    assert(next.value > 0, 'pre: maxFileSizeBytes');
    maxFileSizeBytes = next;
    assert(maxFileSizeBytes.value == next.value, 'post: cap applied');
  }

  void assertFits(StorageBytes size) {
    if (size.value > maxFileSizeBytes.value) {
      throw FileTooLargeException();
    }
  }

  Future<PreparedHouseholdFile> prepare({
    required DocumentId id,
    required PetId petId,
    required MimeType mimeType,
    required List<int> bytes,
    required LocalDocKind kind,
  }) async {
    assert(bytes.isNotEmpty, 'pre: bytes');
    if (!mimeType.isUploadAllowed) {
      throw UnsupportedDocumentTypeException();
    }
    var storedMime = mimeType;
    var storedBytes = bytes;
    if (mimeType == MimeType.heic) {
      storedBytes = await _convertHeic(bytes);
      storedMime = MimeType.jpeg;
    }
    assertFits(StorageBytes(storedBytes.length));
    final prepared = PreparedHouseholdFile(
      id: id,
      petId: petId,
      mimeType: storedMime,
      bytes: storedBytes,
      kind: kind,
    );
    assert(prepared.mimeType.isStoredHouseholdType, 'post: stored type');
    return prepared;
  }

  Future<List<int>> _convertHeic(List<int> bytes) async {
    try {
      final jpeg = await heicConverter.toJpeg(bytes);
      if (jpeg.isEmpty) throw HeicConversionFailedException();
      return jpeg;
    } on HeicConversionFailedException {
      rethrow;
    } catch (_) {
      throw HeicConversionFailedException();
    }
  }
}
