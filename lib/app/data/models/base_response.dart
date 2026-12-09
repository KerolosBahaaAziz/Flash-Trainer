
class BaseResponse {
  final bool success;
  final dynamic data;

  const BaseResponse({
    required this.success,
    this.data,
  });

  factory BaseResponse.fromJson(Map<String, dynamic> json) {
    return BaseResponse(
      success: json['success'] as bool,
      data: json['data'],
    );
  }
}
