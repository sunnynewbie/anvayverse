import '../../../../core/network/api_service.dart';
import '../models/deity_model.dart';

abstract class DeityRemoteDataSource {
  Future<List<DeityModel>> getDeities({String? parentId});
  Future<DeityModel> getDeityById(String id);
}

class DeityRemoteDataSourceImpl implements DeityRemoteDataSource {
  final ApiService apiService;

  DeityRemoteDataSourceImpl({required this.apiService});

  @override
  Future<List<DeityModel>> getDeities({String? parentId}) async {
    final list = await apiService.getDeities(parentId: parentId);
    return list
        .whereType<Map<String, dynamic>>()
        .map(DeityModel.fromJson)
        .toList();
  }

  @override
  Future<DeityModel> getDeityById(String id) async {
    final map = await apiService.getDeityById(id);
    return DeityModel.fromJson(map);
  }
}

