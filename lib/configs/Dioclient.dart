import 'dart:developer';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_localization/flutter_localization.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:saimpex_vendor/configs/ApiConfigs.dart';
import 'package:saimpex_vendor/configs/RetryInterceptor.dart';
import 'package:saimpex_vendor/configs/store_endpoints.dart';
import 'package:saimpex_vendor/utils/app_error.dart';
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
        if (StoreEndpoints.isSwapped(options.path, vendorType)) {
          options.path = StoreEndpoints.forVendorType(options.path, vendorType);
          _toLocalStoreRequest(options);
        }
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
      onResponse: (response, handler) {
        // Local store replies use local_store_menu… keys; the grocery screens
        // read grocery_menu….
        if (response.requestOptions.extra['localStoreKeys'] == true) {
          response.data = StoreEndpoints.toGroceryKeys(response.data);
        }
        return handler.next(response);
      },
    );
  }

  /// Renames grocery_menu… / grocery_tag… request keys (query, form, JSON)
  /// for a local store endpoint, and marks the reply for renaming back.
  static void _toLocalStoreRequest(RequestOptions options) {
    options.extra['localStoreKeys'] = true;
    options.queryParameters = options.queryParameters
        .map((k, v) => MapEntry(StoreEndpoints.toLocalStoreKey(k), v));
    final data = options.data;
    if (data is FormData) {
      options.data = FormData()
        ..fields.addAll(data.fields.map((e) => MapEntry(StoreEndpoints.toLocalStoreKey(e.key), e.value)))
        ..files.addAll(data.files.map((e) => MapEntry(StoreEndpoints.toLocalStoreKey(e.key), e.value)));
    } else if (data is Map) {
      options.data = data.map((k, v) => MapEntry(k is String ? StoreEndpoints.toLocalStoreKey(k) : k, v));
    }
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
        // A save with a photo over mobile data can take longer than the
        // general 20 s; it then said "timed out" though the server had
        // saved it (HS-16). Uploads get 60 s.
        options: isMultipart
            ? Options(
                contentType: Headers.multipartFormDataContentType,
                sendTimeout: const Duration(seconds: 60),
                receiveTimeout: const Duration(seconds: 60),
              )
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
  /// A clean, localized message for the failed call (see app_error.dart):
  /// the server's text in the app language, else no internet / timed out /
  /// server problem / generic. Never the URL or the exception text.
  /// 401 stays the "Unauthorized" sentinel the screens check for.
  String _handleError(DioException e) {
    log("DioException type: ${e.type}, status: ${e.response?.statusCode}");
    if (e.response?.statusCode == 401) return kUnauthorizedError;
    return friendlyError(e);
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
    // false: improve light, colour and sharpness and keep the photo's own
    // background. true: also remove the background (Photoroom, product on white).
    bool removeBackground = false,
  }) async {
    File? tempCompressedOriginal;
    try {
      String pathToUpload = localPath;
      try {
        final originalFile = File(localPath);
        if (await originalFile.exists()) {
          final originalSize = await originalFile.length();
          // The Photoroom route needs a small upload; keeping the background only
          // uploads the photo, so leave it at full quality unless it is huge.
          if (originalSize > (removeBackground ? 1.5 : 6.0) * 1024 * 1024) {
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
                  quality: removeBackground ? 75 : 88,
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

      // Photoroom pipeline: send the photo, get back a link to the processed
      // image (white background, cropped, relit) and download it.
      final enhanceBody = FormData.fromMap({
        'image': await MultipartFile.fromFile(
          pathToUpload,
          filename: originalFilename,
        ),
      });

      final enhanceResponse = await dio.post(
        ApiConfigs.BASE_URL +
            (removeBackground
                ? ApiEndPoints.imageEnhance
                : ApiEndPoints.imageImprove),
        data: enhanceBody,
        options: Options(
          responseType: ResponseType.json,
          receiveTimeout: const Duration(seconds: 120),
          sendTimeout: const Duration(seconds: 120),
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      debugPrint(
        "image-enhance (photoroom) response statusCode: ${enhanceResponse.statusCode}",
      );
      final enhancedUrl = removeBackground
          ? photoroomResultUrl(enhanceResponse.data)
          : keepBackgroundUrl(enhanceResponse.data);
      if (enhancedUrl == null) {
        throw Exception(
          "Image enhancement failed: API did not return an enhanced image link.",
        );
      }

      final File file = await _downloadToTemp(enhancedUrl);
      // A JPEG from the server is already final: re-compressing it would only
      // lose sharpness. The upload limit is 2 MB.
      if (file.path.endsWith('.jpg') && await file.length() <= 1900 * 1024) {
        final bytes = await file.readAsBytes();
        try {
          await file.delete();
        } catch (_) {}
        return bytes;
      }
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
          quality: 90,
        );
        if (compressedFile != null) {
          final compressedBytes = await File(compressedFile.path).readAsBytes();
          debugPrint(
            "[DioClient] Compression successful: "
            "original=${((await file.length()) / 1024).toStringAsFixed(1)} KB, "
            "compressed=${(compressedBytes.length / 1024).toStringAsFixed(1)} KB",
          );
          try {
            await file.delete();
            await File(compressedFile.path).delete();
          } catch (_) {}
          return compressedBytes;
        } else {
          throw Exception("Compressor returned null for path: $targetPath");
        }
      } catch (compressError) {
        try {
          await file.delete();
        } catch (_) {}
        throw Exception("Enhanced image compression failed: $compressError");
      }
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

/// The "improve, keep my background" link: the server uploads the photo and
/// returns where it is on Cloudinary (`data.original_cloudinary_url`); build
/// the improved version from it (never larger than 1600 px, automatic
/// brightness and contrast, vibrance, sharpening, JPEG quality 90). The photo
/// keeps its own background and shape. Null when the response has no such link.
String? keepBackgroundUrl(dynamic responseData) {
  dynamic body = responseData;
  if (body is String) {
    try {
      body = jsonDecode(body);
    } catch (_) {
      return null;
    }
  }
  if (body is! Map) return null;
  final status = body['status'];
  if (status == false || status?.toString() == 'false') return null;
  final data = body['data'];
  if (data is! Map) return null;
  final original = data['original_cloudinary_url']?.toString().trim() ?? '';
  final m = RegExp(
    r'^(https://res\.cloudinary\.com/[^/]+/image/upload/)(v\d+/.+)$',
  ).firstMatch(original);
  if (m == null) return null;
  return '${m[1]}c_limit,w_1600/e_auto_brightness/e_auto_contrast/'
      'e_vibrance:20/e_sharpen:60/q_90,f_jpg/${m[2]}';
}

/// The link to the processed photo in the Photoroom pipeline response
/// (`data.enhanced_url`, or `data.cloudinary_url`), or null when the
/// response is not a success or carries no https link.
String? photoroomResultUrl(dynamic responseData) {
  dynamic body = responseData;
  if (body is String) {
    try {
      body = jsonDecode(body);
    } catch (_) {
      return null;
    }
  }
  if (body is! Map) return null;
  final status = body['status'];
  if (status == false || status?.toString() == 'false') return null;
  final data = body['data'];
  if (data is! Map) return null;
  for (final key in const ['enhanced_url', 'cloudinary_url']) {
    final url = data[key]?.toString().trim() ?? '';
    if (url.startsWith('https://')) return fitWholePhoto(url);
  }
  return null;
}

/// The server's link fills the photo to a square (`c_fill,g_auto`) and
/// compresses it hard (`q_auto,f_auto`: about 165 KB for 1200 px, or a multi-MB
/// PNG). Ask for the whole photo, sharp and rich in colour: `c_pad` on white
/// (fills the frame even for a small photo), 1200 px, vibrance 20, sharpen 60,
/// JPEG quality 90 (about 0.5 MB). This is what backend #328/#331 do; done here too so
/// photos are right while the server still runs the old setting. A link that
/// already has these is left as it is.
String fitWholePhoto(String url) {
  var out = url.replaceFirstMapped(
    RegExp(r'/c_(?:fill,g_auto|l?pad),(ar_[^,/]+),w_\d+(?:,b_white)?(?=/)'),
    (m) => '/c_pad,${m[1]},w_1200,b_white',
  );
  if (!out.contains('/e_sharpen')) {
    out = out.replaceFirst(
      '/e_auto_contrast/',
      '/e_auto_contrast/e_vibrance:20/e_sharpen:60/',
    );
  }
  return out.replaceFirst('/q_auto,f_auto/', '/q_90,f_jpg/');
}

/// Download the processed photo to a temp file. A plain Dio is used so the
/// app's login token is never sent to the image host.
Future<File> _downloadToTemp(String url) async {
  final response = await Dio().get<List<int>>(
    url,
    options: Options(
      responseType: ResponseType.bytes,
      receiveTimeout: const Duration(seconds: 60),
    ),
  );
  final raw = response.data;
  if (raw == null || raw.isEmpty) {
    throw Exception('Enhanced image download was empty.');
  }
  // Photoroom returns a cut-out with a transparent background. JPEG has no
  // transparency, so the compress step below would turn it black. Flatten it
  // onto white first.
  final isJpeg = raw.length > 2 && raw[0] == 0xFF && raw[1] == 0xD8;
  final bytes = isJpeg
      ? Uint8List.fromList(raw)
      : await flattenOnWhite(Uint8List.fromList(raw));
  final ext = isJpeg ? 'jpg' : 'png';
  final tempDir = await getTemporaryDirectory();
  final file = File(
    '${tempDir.path}/enhanced_image_${DateTime.now().millisecondsSinceEpoch}.$ext',
  );
  await file.writeAsBytes(bytes);
  return file;
}

/// Draw an image (PNG/JPEG/WebP bytes) onto an opaque white background and
/// return it as PNG bytes. Falls back to the original bytes if it cannot be decoded.
Future<Uint8List> flattenOnWhite(Uint8List bytes) async {
  try {
    final codec = await ui.instantiateImageCodec(bytes);
    final frame = await codec.getNextFrame();
    final image = frame.image;
    final recorder = ui.PictureRecorder();
    final canvas = ui.Canvas(recorder);
    canvas.drawRect(
      ui.Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
      ui.Paint()..color = const ui.Color(0xFFFFFFFF),
    );
    canvas.drawImage(image, ui.Offset.zero, ui.Paint());
    final flat =
        await recorder.endRecording().toImage(image.width, image.height);
    final data = await flat.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    flat.dispose();
    return data == null ? bytes : data.buffer.asUint8List();
  } catch (_) {
    return bytes;
  }
}
