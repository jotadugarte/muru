import 'package:muru_domain/muru_domain.dart';

/// Flutter web leaves HEIC conversion to the API. REQ-DOC-001
class ProductionHeicConverter implements HeicConverter {
  @override
  Future<List<int>> toJpeg(List<int> heicBytes) async {
    assert(heicBytes.isNotEmpty, 'pre: heic bytes');
    throw HeicConversionFailedException();
  }
}
