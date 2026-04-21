import 'package:dio/dio.dart';
import 'package:e_commerce_app/core/api/api_constants.dart';

class DioHelper {
  final Dio dio;

  DioHelper()
      : dio = Dio(BaseOptions(
          baseUrl: ApiConstants.baseUrl,
          receiveDataWhenStatusError: true,
        ));

  Future<Response> getData(String path, Map<String, dynamic> query) async {
    return await dio.get(path, queryParameters: query);
  }
}