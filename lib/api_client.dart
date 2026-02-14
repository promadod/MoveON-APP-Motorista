import 'package:dio/dio.dart';

class ApiClient {
  final Dio dio = Dio(BaseOptions(
    baseUrl: 'http://oneiratech01.pythonanywhere.com//api/',
  ));
}