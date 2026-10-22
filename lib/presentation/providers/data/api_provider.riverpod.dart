import 'package:mi_transfermovil/data/datasources/api.dart';
import 'package:mi_transfermovil/domain/repositories/remote/remote_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final apiProvider = Provider<RemoteRepository>((ref) {
  return ApiConsumer.getInstance();
});
