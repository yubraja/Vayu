class APIResponse<T> {
  final bool success;
  final  T? data;
  final String? message;
  final int? statusCode;

  APIResponse(
      {required this.success, this.data, this.message, this.statusCode});
}
