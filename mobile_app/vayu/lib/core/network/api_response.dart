class APIResponse<T> {
  final bool success;
  final  dynamic data;
  final String? message;
  final int? statusCode;

  APIResponse(
      {required this.success, this.data, this.message, this.statusCode});
}
