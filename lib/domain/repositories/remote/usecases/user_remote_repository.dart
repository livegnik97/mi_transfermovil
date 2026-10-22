import 'package:mi_transfermovil/data/dio/custom_response.dart';
import 'package:mi_transfermovil/domain/entities/user_entity.dart';

abstract class UserRemoteRepository {
  Future<CustomResponse<UserEntity>> getMyInfo();
}
