import 'package:zuraffa_commerce/commerce.dart';
import 'package:zuraffa_commerce_example/src/domain/domain.dart';

/// Object storage for merchant and customer media.
///
/// The live adapter is `MinioClient` from the fleet storage package; tests and
/// the example run on [InMemoryMediaBucket] until an endpoint exists.
abstract interface class MediaBucketPort {
  Future<Result<MediaAsset, AppFailure>> upload(
    MediaAsset asset,
    List<int> bytes,
  );

  Future<Result<List<int>, AppFailure>> download(MediaAsset asset);

  Future<Result<List<String>, AppFailure>> list(
    String bucket, {
    required String ownerTenantId,
    String? prefix,
  });
}

/// Mock-first [MediaBucketPort]: byte storage in memory, per tenant.
final class InMemoryMediaBucket implements MediaBucketPort {
  // `this._failWith` would make the named parameter library-private; callers
  // in other libraries pass `failWith:`.
  // ignore: prefer_initializing_formals
  InMemoryMediaBucket({AppFailure Function()? failWith}) : _failWith = failWith;

  final AppFailure Function()? _failWith;
  final Map<String, List<int>> _objects = <String, List<int>>{};

  String _key(MediaAsset asset) =>
      '${asset.bucket}/${asset.ownerTenantId}/${asset.objectKey}';

  static String _checksum(List<int> bytes) {
    var hash = 0x811c9dc5;
    for (final byte in bytes) {
      hash = (hash ^ byte) * 0x01000193 & 0xffffffff;
    }
    return hash.toRadixString(16).padLeft(8, '0');
  }

  @override
  Future<Result<MediaAsset, AppFailure>> upload(
    MediaAsset asset,
    List<int> bytes,
  ) async {
    final failure = _failWith?.call();
    if (failure != null) return Err(failure);
    _objects[_key(asset)] = List<int>.of(bytes);
    return Ok(asset.copyWith(checksum: _checksum(bytes)));
  }

  @override
  Future<Result<List<int>, AppFailure>> download(MediaAsset asset) async {
    final bytes = _objects[_key(asset)];
    if (bytes == null) {
      return Err(AppFailure.notFound(message: 'no object at ${_key(asset)}'));
    }
    return Ok(List<int>.of(bytes));
  }

  @override
  Future<Result<List<String>, AppFailure>> list(
    String bucket, {
    required String ownerTenantId,
    String? prefix,
  }) async {
    final base = '$bucket/$ownerTenantId/';
    final keys =
        _objects.keys
            .where((key) => key.startsWith(base))
            .map((key) => key.substring(base.length))
            .where((key) => prefix == null || key.startsWith(prefix))
            .toList()
          ..sort();
    return Ok(keys);
  }
}
