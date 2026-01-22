import 'package:dio/dio.dart';
import 'package:fitcheck/core/error/failures.dart';

/// Background removal işlemi için API isteği sonucu
class BackgroundRemovalResponse {
  final String processedImageUrl;
  final String originalImageUrl;
  final bool success;
  final String? errorMessage;
  final DateTime processedDate;

  BackgroundRemovalResponse({
    required this.processedImageUrl,
    required this.originalImageUrl,
    required this.success,
    this.errorMessage,
    required this.processedDate,
  });

  factory BackgroundRemovalResponse.fromJson(Map<String, dynamic> json) {
    return BackgroundRemovalResponse(
      processedImageUrl: json['processedImageUrl'] ?? '',
      originalImageUrl: json['originalImageUrl'] ?? '',
      success: json['success'] ?? false,
      errorMessage: json['errorMessage'],
      processedDate: DateTime.parse(json['processedDate'] ?? DateTime.now().toIso8601String()),
    );
  }

  Map<String, dynamic> toJson() => {
        'processedImageUrl': processedImageUrl,
        'originalImageUrl': originalImageUrl,
        'success': success,
        'errorMessage': errorMessage,
        'processedDate': processedDate.toIso8601String(),
      };
}

/// Arka plan silme servisi
/// Fotoğrafların arka planını kaldırmak için external API'ye istek gönderir
class BackgroundRemovalService {
  final Dio _dio;
  late String _apiKey;
  late String _baseUrl;

  // Desteklenen API'ler
  static const String removeImageBg = 'remove.bg';
  static const String bgRemover = 'bgremover';
  static const String clipdrop = 'clipdrop';

  BackgroundRemovalService({
    Dio? dio,
    String apiKey = '',
    String baseUrl = 'https://api.remove.bg/v1.0',
  })  : _dio = dio ?? Dio(),
        _apiKey = apiKey,
        _baseUrl = baseUrl {
    _initializeDio();
  }

  /// Dio yapılandırması
  void _initializeDio() {
    _dio.options = BaseOptions(
      baseUrl: _baseUrl,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      headers: {
        'Content-Type': 'multipart/form-data',
      },
    );
  }

  /// API anahtarı güncelle (uygulamada daha sonra auth servisten alınacak)
  void setApiKey(String apiKey) {
    _apiKey = apiKey;
    _dio.options.headers['X-Api-Key'] = apiKey;
  }

  /// Belirtilen API'yi ayarla
  void setBaseUrl(String baseUrl, {String apiType = removeImageBg}) {
    _baseUrl = baseUrl;
    _dio.options.baseUrl = baseUrl;

    if (apiType == removeImageBg) {
      // Remove.bg için headers
      _dio.options.headers['X-Api-Key'] = _apiKey;
    } else if (apiType == clipdrop) {
      // Clipdrop için headers
      _dio.options.headers['X-Api-Key'] = _apiKey;
      _dio.options.headers['Accept'] = 'image/png';
    }
  }

  /// Dosya yolundan arka planı sil
  /// Returns: İşlenen görselin URL'si veya hata
  Future<BackgroundRemovalResponse> removeBackgroundFromFile(
    String filePath, {
    String apiType = removeImageBg,
  }) async {
    try {
      if (_apiKey.isEmpty) {
        throw ServerFailure(message: 'API anahtarı ayarlanmamış');
      }

      final formData = FormData.fromMap({
        'image_file': await MultipartFile.fromFile(filePath),
        'size': 'auto', // or 'hd', 'medium', 'preview'
      });

      final response = await _dio.post(
        '/removebg',
        data: formData,
        options: Options(
          responseType: ResponseType.json,
        ),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return BackgroundRemovalResponse(
          processedImageUrl: response.data['result_url'] ?? '',
          originalImageUrl: filePath,
          success: true,
          processedDate: DateTime.now(),
        );
      } else {
        throw ServerFailure(
          message: 'API Hatası: ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      return BackgroundRemovalResponse(
        processedImageUrl: '',
        originalImageUrl: filePath,
        success: false,
        errorMessage: e.message ?? 'Arka plan silme başarısız',
        processedDate: DateTime.now(),
      );
    } catch (e) {
      return BackgroundRemovalResponse(
        processedImageUrl: '',
        originalImageUrl: filePath,
        success: false,
        errorMessage: 'Beklenmeyen hata: ${e.toString()}',
        processedDate: DateTime.now(),
      );
    }
  }

  /// URL'den arka planı sil
  Future<BackgroundRemovalResponse> removeBackgroundFromUrl(
    String imageUrl, {
    String apiType = removeImageBg,
  }) async {
    try {
      if (_apiKey.isEmpty) {
        throw ServerFailure(message: 'API anahtarı ayarlanmamış');
      }

      final formData = FormData.fromMap({
        'image_url': imageUrl,
        'size': 'auto',
      });

      final response = await _dio.post(
        '/removebg',
        data: formData,
        options: Options(
          responseType: ResponseType.json,
        ),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return BackgroundRemovalResponse(
          processedImageUrl: response.data['result_url'] ?? '',
          originalImageUrl: imageUrl,
          success: true,
          processedDate: DateTime.now(),
        );
      } else {
        throw ServerFailure(
          message: 'API Hatası: ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      return BackgroundRemovalResponse(
        processedImageUrl: '',
        originalImageUrl: imageUrl,
        success: false,
        errorMessage: e.message ?? 'Arka plan silme başarısız',
        processedDate: DateTime.now(),
      );
    } catch (e) {
      return BackgroundRemovalResponse(
        processedImageUrl: '',
        originalImageUrl: imageUrl,
        success: false,
        errorMessage: 'Beklenmeyen hata: ${e.toString()}',
        processedDate: DateTime.now(),
      );
    }
  }

  /// API kullanılabilirliğini kontrol et (bağlantı testi)
  Future<bool> healthCheck() async {
    try {
      final response = await _dio.get(
        '/health',
        options: Options(validateStatus: (status) => true),
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  /// Kalan API kullanım hakkını al (API tarafından sağlanırsa)
  Future<int?> getRemainingApiCredits() async {
    try {
      final response = await _dio.get('/account');

      if (response.statusCode == 200) {
        return response.data['credits_remaining'] as int?;
      }
      return null;
    } catch (e) {
      return null;
    }
  }
}
