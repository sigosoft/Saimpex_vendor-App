import 'dart:developer';
import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_localization/flutter_localization.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:saimpex_vendor/configs/ApiConfigs.dart';
import 'package:saimpex_vendor/configs/RetryInterceptor.dart';
import 'package:saimpex_vendor/configs/store_endpoints.dart';
import 'package:saimpex_vendor/utils/utils.dart';

class DioClient {
  static final DioClient _instance = DioClient._internal();
  factory DioClient() => _instance;
  final FlutterLocalization localization = FlutterLocalization.instance;
  Dio dio = Dio();

  DioClient._internal() {
    dio
      ..options.baseUrl = ApiConfigs.BASE_URL.endsWith('/')
          ? ApiConfigs.BASE_URL
          : "${ApiConfigs.BASE_URL}/"
      ..options.connectTimeout = Duration(seconds: 20)
      ..options.receiveTimeout = Duration(seconds: 20)
      ..options.headers = {
        "Accept": "application/json",
        "Content-Type": "application/json",
      };

    dio.interceptors.add(_authInterceptor());
    dio.interceptors.add(RetryInterceptor(dio: dio));
    // Request logs only in debug builds; release builds log nothing.
    if (kDebugMode) dio.interceptors.add(_loggingInterceptor());
  }

  /// Auth Interceptor: guarantees Authorization header is automatically attached to every request
  InterceptorsWrapper _authInterceptor() {
    return InterceptorsWrapper(
      onRequest: (options, handler) async {
        // Local store vendors: grocery endpoints → localStore* (V12, §6.23).
        final vendorType = (await getSavedObject('vendorType'))?.toString();
        options.path = StoreEndpoints.forVendorType(options.path, vendorType);
        final path = options.path;
        final isLogin = path.contains(ApiEndPoints.login) || path.contains('/login');
        if (!isLogin) {
          final authHeader = options.headers["Authorization"]?.toString();
          if (authHeader == null ||
              authHeader.isEmpty ||
              authHeader == "Bearer " ||
              authHeader == "Bearer null" ||
              authHeader == "Bearer false") {
            final token = (await getSavedObject("token"))?.toString();
            if (token != null &&
                token.isNotEmpty &&
                token != "null" &&
                token != "false" &&
                token != "home_cleaning_mock_token") {
              options.headers["Authorization"] = "Bearer $token";
              dio.options.headers["Authorization"] = "Bearer $token";
            }
          }
        }
        return handler.next(options);
      },
    );
  }

  /// Logger Interceptor
  InterceptorsWrapper _loggingInterceptor() {
    return InterceptorsWrapper(
      onRequest: (options, handler) {
        log("➡️ REQUEST: ${options.method} ${options.uri}");
        // Never print the bearer token, even in debug logs.
        final safeHeaders = Map.of(options.headers)
          ..updateAll((k, v) => k.toLowerCase() == 'authorization' ? 'Bearer ***' : v);
        log("Headers: $safeHeaders");
        final requestData = options.data;
        if (requestData is FormData) {
          final fields = requestData.fields
              .map((e) => "${e.key}: ${e.value}")
              .join(", ");
          final files = requestData.files
              .map((e) => "${e.key}: ${e.value.filename ?? 'file'}")
              .join(", ");
          log("Data(FormData) fields: {$fields}");
          if (files.isNotEmpty) {
            log("Data(FormData) files: {$files}");
          }
        } else {
          log("Data: $requestData");
        }
        return handler.next(options);
      },
      onResponse: (response, handler) {
        log("⬅️ RESPONSE: ${response.statusCode} ${response.data}");
        final apiName = response.requestOptions.path;
        debugPrint(
          "✅ API SUCCESS: ${response.requestOptions.method} "
          "(Status code: ${response.statusCode}) "
          "API: $apiName",
        );
        return handler.next(response);
      },
      onError: (DioException error, handler) {
        log("❌ ERROR: ${error.error}");
        final apiName = error.requestOptions.path;
        debugPrint(
          "❌ API ERROR: ${error.requestOptions.method} "
          "(Status code: ${error.response?.statusCode ?? 'No response'}) "
          "API: $apiName",
        );
        debugPrint(
          "❌ API ERROR QUERY: ${error.requestOptions.queryParameters}",
        );
        debugPrint("❌ API ERROR BODY: ${error.requestOptions.data}");
        debugPrint("❌ API ERROR RESPONSE: ${error.response?.data}");
        return handler.next(error);
      },
    );
  }

  String _resolvePath(String path) {
    if (path.startsWith('http://') || path.startsWith('https://')) {
      return path;
    }
    final base = (dio.options.baseUrl.isNotEmpty ? dio.options.baseUrl : ApiConfigs.BASE_URL).trim();
    if (base.isEmpty) return path;

    final cleanBase = base.endsWith('/') ? base.substring(0, base.length - 1) : base;
    final cleanPath = path.startsWith('/') ? path.substring(1) : path;

    if (cleanBase.endsWith('/api')) {
      if (!cleanPath.startsWith('vendor/') && !cleanPath.startsWith('vendorapp/')) {
        return '$cleanBase/vendorapp/$cleanPath';
      }
      return '$cleanBase/$cleanPath';
    }

    if (cleanBase.endsWith('/vendor') && cleanPath.startsWith('vendor/')) {
      return '$cleanBase/${cleanPath.substring(7)}';
    }
    if (cleanBase.endsWith('/vendorapp') && cleanPath.startsWith('vendorapp/')) {
      return '$cleanBase/${cleanPath.substring(10)}';
    }
    if (cleanBase.endsWith('/vendor') && cleanPath.startsWith('vendorapp/')) {
      final rootApi = cleanBase.substring(0, cleanBase.length - 7);
      return '$rootApi/$cleanPath';
    }
    if (cleanBase.endsWith('/vendorapp') && cleanPath.startsWith('vendor/')) {
      final rootApi = cleanBase.substring(0, cleanBase.length - 10);
      return '$rootApi/$cleanPath';
    }

    return '$cleanBase/$cleanPath';
  }

  /// Common GET Method
  Future<Response> get(String path, {Map<String, dynamic>? query}) async {
    try {
      return await dio.get(_resolvePath(path), queryParameters: query);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Common POST Method
  Future<Response> post(
    String path, {
    dynamic body,
    Map<String, dynamic>? query,
  }) async {
    try {
      final isMultipart = body is FormData;
      return await dio.post(
        _resolvePath(path),
        data: body,
        queryParameters: query,
        options: isMultipart
            ? Options(contentType: Headers.multipartFormDataContentType)
            : null,
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Add token dynamically
  void updateToken(String token) {
    dio.options.headers["Authorization"] = "Bearer $token";
  }

  // GLOBAL ERROR HANDLING
  String _handleError(DioException e) {
    if (e.response != null) {
      final data = e.response!.data;
      final statusCode = e.response!.statusCode;

      if (statusCode == 422 && data is Map) {
        final msg = data['message'];

        if (msg is Map) {
          final langCode = localization.currentLocale?.languageCode ?? 'en';
          final langKey = langCode == 'ar'
              ? 'message_ar'
              : langCode == 'fr'
              ? 'message_fr'
              : 'message_en';
          // Nested structure: message.request_id.message_en (or message_fr, message_ar)
          for (final entry in msg.entries) {
            final value = entry.value;
            if (value is Map) {
              final list = value[langKey];
              if (list is List && list.isNotEmpty) {
                return list.first.toString();
              }
              final en = value['message_en'];
              if (en is List && en.isNotEmpty) return en.first.toString();
            } else if (value is List && value.isNotEmpty) {
              return value.first.toString();
            }
          }
          // Fallback: first key's value as list
          final keys = msg.keys.toList();
          if (keys.isNotEmpty) {
            final firstValue = msg[keys[0]];
            if (firstValue is List && firstValue.isNotEmpty) {
              return firstValue.first.toString();
            }
          }
        }

        if (msg is String) {
          return msg;
        }

        return "Validation failed";
      } else if (statusCode == 500) {
        // Get.to(ServerDown());
        return "Server error occurred";
      } else if (statusCode == 401) {
        return "Unauthorized";
      } else {
        // Log more details about the error
        log("Error Status Code: $statusCode");
        log("Error Data: $data");
        if (data is Map && data['message'] != null) {
          final msg = data['message'];
          if (msg is String) return msg;
          if (msg is Map) {
            final langCode = localization.currentLocale?.languageCode ?? 'en';
            final langKey = langCode == 'ar'
                ? 'message_ar'
                : langCode == 'fr'
                ? 'message_fr'
                : 'message_en';
            for (final entry in msg.entries) {
              final value = entry.value;
              if (value is Map) {
                final list = value[langKey];
                if (list is List && list.isNotEmpty) {
                  return list.first.toString();
                }
                final en = value['message_en'];
                if (en is List && en.isNotEmpty) return en.first.toString();
              } else if (value is List && value.isNotEmpty) {
                return value.first.toString();
              }
            }
            final keys = msg.keys.toList();
            if (keys.isNotEmpty) {
              final firstValue = msg[keys[0]];
              if (firstValue is List && firstValue.isNotEmpty) {
                return firstValue.first.toString();
              }
              if (firstValue is String) return firstValue;
            }
          }
        }
        return "Something went wrong. Code: $statusCode";
      }

      // if (data['message'] != null) {
      //   if (data['message'] is String) return data['message'];
      //
      //   if (data['message'] is Map) {
      //     final msg = data['message'] as Map;
      //     final firstKey = msg.keys.first;
      //     final firstValue = msg[firstKey];
      //
      //     if (firstValue is List && firstValue.isNotEmpty) {
      //       return firstValue.first;
      //     }
      //   }
      // }
      //
      // return "Something went wrong. Code: $statusCode";
    }

    if (e.type == DioExceptionType.connectionError) {
      return "No Internet Connection";
    }

    if (e.type == DioExceptionType.connectionTimeout) {
      return "Connection Timeout. Try again.";
    }

    if (e.type == DioExceptionType.receiveTimeout) {
      return "Receive Timeout. Try again.";
    }

    if (e.type == DioExceptionType.sendTimeout) {
      return "Send Timeout. Try again.";
    }

    // Log the error type and message for debugging
    log("DioException Type: ${e.type}");
    log("DioException Message: ${e.message}");
    if (e.response != null) {
      log("Response Status: ${e.response!.statusCode}");
      log("Response Data: ${e.response!.data}");
    }

    return "Unexpected error occurred: ${e.message ?? e.type.toString()}";
  }

  /// Enhance an image using the imageEnhance endpoint.
  Future<Uint8List?> enhanceImageBytes(
    String localPath,
    String originalFilename, {
    String preset = 'general',
    String prompt =
        'Enhance image quality, improve sharpness, lighting, colors and details while preserving the original content and composition.',
    int width = 1024,
    int height = 1024,
    String format = 'png',
  }) async {
    File? tempCompressedOriginal;
    try {
      String pathToUpload = localPath;
      try {
        final originalFile = File(localPath);
        if (await originalFile.exists()) {
          final originalSize = await originalFile.length();
          if (originalSize > 1.5 * 1024 * 1024) {
            debugPrint(
              "[DioClient] Original image is large (${(originalSize / 1024 / 1024).toStringAsFixed(1)} MB). Compressing before enhancement...",
            );
            final tempDir = await getTemporaryDirectory();
            final targetPath =
                '${tempDir.path}/pre_enhance_${DateTime.now().millisecondsSinceEpoch}.jpg';
            final compressedFile =
                await FlutterImageCompress.compressAndGetFile(
                  localPath,
                  targetPath,
                  format: CompressFormat.jpeg,
                  quality: 75,
                );
            if (compressedFile != null) {
              pathToUpload = compressedFile.path;
              tempCompressedOriginal = File(compressedFile.path);
              debugPrint(
                "[DioClient] Compressed original size: ${(await tempCompressedOriginal.length() / 1024).toStringAsFixed(1)} KB",
              );
            }
          }
        }
      } catch (compressError) {
        debugPrint(
          "[DioClient] Pre-enhancement compression failed: $compressError",
        );
      }

      final enhanceBodyMap = <String, dynamic>{
        'image': await MultipartFile.fromFile(
          pathToUpload,
          filename: originalFilename,
        ),
        'file': await MultipartFile.fromFile(
          pathToUpload,
          filename: originalFilename,
        ),
        'preset': preset,
        'prompt': prompt,
        'width': width.toString(),
        'height': height.toString(),
        'format': format,
      };
      final enhanceBody = FormData.fromMap(enhanceBodyMap);

      final enhanceResponse = await dio.post(
        ApiConfigs.BASE_URL + ApiEndPoints.imageEnhance,
        data: enhanceBody,
        options: Options(
          responseType: ResponseType.json,
          receiveTimeout: const Duration(seconds: 120),
          sendTimeout: const Duration(seconds: 120),
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      final responseData = enhanceResponse.data;
      debugPrint(
        "openai-image-enhance response statusCode: ${enhanceResponse.statusCode}",
      );
      debugPrint("openai-image-enhance response data: $responseData");
      String? base64Str;

      if (responseData is Map) {
        final dataField = responseData['data'];
        if (dataField is Map) {
          base64Str = dataField['enhanced_image_base64']?.toString();
        }
        base64Str ??= responseData['enhanced_image_base64']?.toString();
      } else if (responseData is String) {
        try {
          final map = jsonDecode(responseData);
          if (map is Map) {
            final dataField = map['data'];
            if (dataField is Map) {
              base64Str = dataField['enhanced_image_base64']?.toString();
            }
            base64Str ??= map['enhanced_image_base64']?.toString();
          }
        } catch (_) {}
      }

      if (base64Str == null || base64Str.isEmpty) {
        throw Exception(
          "Image enhancement failed: API did not return enhanced image base64.",
        );
      }

      final File file = await base64ToFile(base64Str);
      return await _compressEnhancedFile(file);
    } catch (e) {
      debugPrint("DioClient enhanceImageBytes error: $e");
      rethrow;
    } finally {
      if (tempCompressedOriginal != null) {
        try {
          await tempCompressedOriginal.delete();
        } catch (_) {}
      }
    }
  }

  /// Enhance a food photo with the backend's Photoroom pipeline
  /// (background cut-out on white, then Cloudinary smart crop and relight).
  ///
  /// The backend returns a Cloudinary URL, so the image is downloaded and
  /// re-encoded as JPEG; callers get bytes, same as [enhanceImageBytes].
  /// Throws [ImageEnhanceRateLimitedException] on HTTP 429, and a plain
  /// [Exception] for any other failure (including 503 while the backend
  /// feature flag is off) so callers can fall back to the original image.
  Future<Uint8List> enhanceFoodPhotoBytes(
    String localPath,
    String originalFilename,
  ) async {
    File? shrunkOriginal;
    try {
      shrunkOriginal = await _shrinkForUpload(localPath);
      final body = FormData.fromMap({
        'image': await MultipartFile.fromFile(
          shrunkOriginal?.path ?? localPath,
          filename: originalFilename,
        ),
      });

      final response = await dio.post(
        ApiConfigs.BASE_URL + ApiEndPoints.foodPhotoEnhance,
        data: body,
        options: Options(
          responseType: ResponseType.json,
          receiveTimeout: const Duration(seconds: 120),
          sendTimeout: const Duration(seconds: 120),
          // Read every status here so the error is handled below, not by Dio.
          validateStatus: (status) => status != null,
        ),
      );

      final statusCode = response.statusCode ?? 0;
      debugPrint("food-photo-pipeline response statusCode: $statusCode");
      if (statusCode == 429) {
        throw const ImageEnhanceRateLimitedException();
      }

      dynamic responseData = response.data;
      if (responseData is String) {
        try {
          responseData = jsonDecode(responseData);
        } catch (_) {}
      }
      final dataField = responseData is Map ? responseData['data'] : null;
      final enhancedUrl =
          dataField is Map ? dataField['enhanced_url']?.toString() : null;

      if (statusCode != 200 ||
          enhancedUrl == null ||
          !enhancedUrl.startsWith('https://')) {
        throw Exception(
          "Food photo enhancement failed (HTTP $statusCode, "
          "status: ${dataField is Map ? dataField['status'] : 'unknown'}).",
        );
      }

      // Plain Dio on purpose: the shared client attaches the vendor's
      // Bearer token, which must not be sent to Cloudinary.
      final download = await Dio().get<List<int>>(
        enhancedUrl,
        options: Options(
          responseType: ResponseType.bytes,
          receiveTimeout: const Duration(seconds: 60),
          // Cloudinary f_auto picks the format from Accept; ask for one the
          // JPEG re-encoder can always decode.
          headers: {'Accept': 'image/jpeg,image/png;q=0.9'},
        ),
      );
      final bytes = download.data;
      if (bytes == null || bytes.isEmpty) {
        throw Exception("Food photo enhancement failed: empty image download.");
      }

      final tempDir = await getTemporaryDirectory();
      final downloaded = File(
        '${tempDir.path}/food_photo_${DateTime.now().millisecondsSinceEpoch}.img',
      );
      await downloaded.writeAsBytes(bytes);
      return await _compressEnhancedFile(downloaded);
    } catch (e) {
      debugPrint("DioClient enhanceFoodPhotoBytes error: $e");
      rethrow;
    } finally {
      if (shrunkOriginal != null) {
        try {
          await shrunkOriginal.delete();
        } catch (_) {}
      }
    }
  }

  /// Compress images over 1.5 MB to JPEG before upload. Returns the temp
  /// file (caller deletes it), or null when the original can be sent as is.
  Future<File?> _shrinkForUpload(String localPath) async {
    try {
      final originalFile = File(localPath);
      if (!await originalFile.exists() ||
          await originalFile.length() <= 1.5 * 1024 * 1024) {
        return null;
      }
      final tempDir = await getTemporaryDirectory();
      final compressed = await FlutterImageCompress.compressAndGetFile(
        localPath,
        '${tempDir.path}/pre_enhance_${DateTime.now().millisecondsSinceEpoch}.jpg',
        format: CompressFormat.jpeg,
        quality: 75,
      );
      return compressed == null ? null : File(compressed.path);
    } catch (e) {
      debugPrint("[DioClient] Pre-enhancement compression failed: $e");
      return null;
    }
  }

  /// Re-encode an enhanced image as JPEG (quality 80) and return its bytes.
  /// Deletes [file] and the compressed copy.
  Future<Uint8List> _compressEnhancedFile(File file) async {
    try {
      final targetPath = file.path.replaceFirst(
        RegExp(r'\.[^\.]+$'),
        '_compressed.jpg',
      );
      debugPrint("[DioClient] Compressing enhanced image...");
      final compressedFile = await FlutterImageCompress.compressAndGetFile(
        file.path,
        targetPath,
        format: CompressFormat.jpeg,
        quality: 80,
      );
      if (compressedFile == null) {
        throw Exception("Compressor returned null for path: $targetPath");
      }
      final compressedBytes = await File(compressedFile.path).readAsBytes();
      debugPrint(
        "[DioClient] Compression successful: "
        "original=${((await file.length()) / 1024).toStringAsFixed(1)} KB, "
        "compressed=${(compressedBytes.length / 1024).toStringAsFixed(1)} KB",
      );
      try {
        await File(compressedFile.path).delete();
      } catch (_) {}
      return compressedBytes;
    } catch (compressError) {
      throw Exception("Enhanced image compression failed: $compressError");
    } finally {
      try {
        await file.delete();
      } catch (_) {}
    }
  }
}

const String kEnhanceRateLimitedMessage =
    'Too many photo enhancements. Original photo used; try again in a minute.';

/// The backend rate-limits paid enhancement calls (20 per minute).
class ImageEnhanceRateLimitedException implements Exception {
  const ImageEnhanceRateLimitedException();

  @override
  String toString() =>
      'ImageEnhanceRateLimitedException: too many enhancement requests';
}

/// Helper to convert a base64 string to a File with MIME detection.
Future<File> base64ToFile(String base64Str) async {
  // Extract MIME type and cleaner base64 string
  String mimeType = 'image/jpeg';
  String cleanBase64 = base64Str;

  if (base64Str.startsWith('data:')) {
    final int colonIndex = base64Str.indexOf(':');
    final int semicolonIndex = base64Str.indexOf(';');
    if (colonIndex != -1 &&
        semicolonIndex != -1 &&
        semicolonIndex > colonIndex) {
      mimeType = base64Str.substring(colonIndex + 1, semicolonIndex);
    }
    final int commaIndex = base64Str.indexOf(',');
    if (commaIndex != -1) {
      cleanBase64 = base64Str.substring(commaIndex + 1);
    }
  }

  // Detect extension
  String extension = 'jpg';
  if (mimeType.contains('png')) {
    extension = 'png';
  } else if (mimeType.contains('gif')) {
    extension = 'gif';
  } else if (mimeType.contains('webp')) {
    extension = 'webp';
  } else if (mimeType.contains('jpeg') || mimeType.contains('jpg')) {
    extension = 'jpg';
  }

  // Clean whitespaces/newlines from base64 string
  cleanBase64 = cleanBase64.replaceAll(RegExp(r'\s+'), '');
  int remainder = cleanBase64.length % 4;
  if (remainder > 0) {
    cleanBase64 += '=' * (4 - remainder);
  }
  final bytes = base64Decode(cleanBase64);

  final tempDir = await getTemporaryDirectory();
  final tempFile = File(
    '${tempDir.path}/enhanced_image_${DateTime.now().millisecondsSinceEpoch}.$extension',
  );
  await tempFile.writeAsBytes(bytes);
  return tempFile;
}
