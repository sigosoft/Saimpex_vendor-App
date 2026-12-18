import 'package:saimpex_vendor/utils/photo_flow.dart';
import 'package:saimpex_vendor/resources/fonts.dart';
import 'package:saimpex_vendor/utils/api_message.dart';
import 'dart:async';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:saimpex_vendor/configs/ApiConfigs.dart';
import 'package:saimpex_vendor/configs/Dioclient.dart';
import 'package:saimpex_vendor/generated/l10n.dart';
import 'package:saimpex_vendor/model/delivery_boys_model.dart';
import 'package:saimpex_vendor/resources/colors.dart';
import 'package:saimpex_vendor/utils/utils.dart';
import 'package:saimpex_vendor/utils/widgets/app_loader.dart';
import 'package:get/get.dart' hide MultipartFile, FormData;
import 'package:saimpex_vendor/utils/widgets/app_network_image.dart';

class AddDeliveryBoyScreen extends StatefulWidget {
  const AddDeliveryBoyScreen({super.key, this.deliveryBoy});

  final DeliveryBoy? deliveryBoy;

  @override
  State<AddDeliveryBoyScreen> createState() => _AddDeliveryBoyScreenState();
}

class _AddDeliveryBoyScreenState extends State<AddDeliveryBoyScreen> {
  final _formKey = GlobalKey<FormState>();

  // Personal controllers
  final _nameController = TextEditingController();
  final _countryCodeController = TextEditingController();
  final _mobileController = TextEditingController();
  final _emailController = TextEditingController();
  final _addressController = TextEditingController();
  final _licenseController = TextEditingController();

  // Salary & Bank controllers
  final _salaryController = TextEditingController();
  final _countryController = TextEditingController();
  final _bankNameController = TextEditingController();
  final _accountHolderController = TextEditingController();
  final _accountNumberController = TextEditingController();
  final _ifscController = TextEditingController();

  String? _selectedGender;
  final List<String> _genderOptions = ['Male', 'Female'];

  File? _imageFile;
  File? _idProofFile;
  String? _existingImageUrl;
  String? _existingIdProofUrl;
  String? _addedOnTime;
  bool _isSubmitting = false;
  bool _isLoadingDetails = false;
  bool _isLoadingCountryCodes = false;
  List<Map<String, dynamic>> _countryCodes = [];
  int? _selectedCountryCodeId;

  bool get _isEditing => widget.deliveryBoy != null;

  /// Saimpex's own delivery partners are not the seller's to delete: the
  /// server marks the ones this seller added with `can_delete: true`.
  bool get _canDelete {
    final v = widget.deliveryBoy?.rawJson?['can_delete'];
    return v != false && v != 0 && v != '0';
  }

  String? _resolveVal(Map<String, dynamic> data, List<String> keys) {
    // 1. Direct keys on top-level
    for (final k in keys) {
      if (data.containsKey(k) && data[k] != null) {
        final val = data[k].toString().trim();
        if (val.isNotEmpty && val != 'null') return val;
      }
    }
    // 2. Check nested objects
    for (final containerKey in [
      'delivery_staff',
      'deliveryStaff',
      'delivery_boy',
      'deliveryBoy',
      'staff',
      'user',
      'bank_detail',
      'bank_details',
      'bank_info',
      'bank',
      'document',
      'documents',
    ]) {
      final container = data[containerKey];
      if (container is Map) {
        final subMap = Map<String, dynamic>.from(container);
        for (final k in keys) {
          if (subMap.containsKey(k) && subMap[k] != null) {
            final val = subMap[k].toString().trim();
            if (val.isNotEmpty && val != 'null') return val;
          }
        }
      }
    }
    return null;
  }

  void _safeMerge(Map<String, dynamic> target, Map<String, dynamic> source) {
    source.forEach((key, value) {
      if (value != null &&
          value.toString().trim().isNotEmpty &&
          value.toString().trim() != 'null') {
        target[key] = value;
      }
    });
  }

  void _populateFields(Map<String, dynamic> data) {
    final name = _resolveVal(data, [
      'name',
      'full_name',
      'delivery_boy_name',
      'delivery_staff_name',
      'username',
      'user_name',
    ]);
    if (name != null) _nameController.text = name;

    final code = _resolveVal(data, [
      'country_code',
      'countryCode',
      'phone_code',
      'dial_code',
      'code',
    ]);
    if (code != null) _countryCodeController.text = code;

    final codeIdRaw = _resolveVal(data, [
      'country_code_id',
      'countryCodeId',
    ]);
    final parsedId = int.tryParse(codeIdRaw ?? '');
    if (parsedId != null && parsedId > 0) {
      _selectedCountryCodeId = parsedId;
    }
    _syncCountryCodeSelection();

    final mobile = _resolveVal(data, [
      'mobile',
      'phone',
      'mobile_number',
      'phone_number',
      'contact_number',
    ]);
    if (mobile != null) _mobileController.text = mobile;

    final email = _resolveVal(data, [
      'email',
      'email_address',
      'mail',
    ]);
    if (email != null) _emailController.text = email;

    final address = _resolveVal(data, [
      'address',
      'full_address',
      'location',
    ]);
    if (address != null) _addressController.text = address;

    final license = _resolveVal(data, [
      'license_number',
      'license',
      'licenseNumber',
      'license_no',
      'driving_license',
    ]);
    if (license != null) _licenseController.text = license;

    final salary = _resolveVal(data, [
      'monthly_salary',
      'salary',
      'monthlySalary',
      'amount',
    ]);
    if (salary != null) _salaryController.text = salary;

    final country = _resolveVal(data, [
      'country',
      'country_name',
      'countryName',
    ]);
    if (country != null) _countryController.text = country;

    final bank = _resolveVal(data, [
      'bank_name',
      'bank',
      'bankName',
      'bank_title',
    ]);
    if (bank != null) _bankNameController.text = bank;

    final holder = _resolveVal(data, [
      'account_holder_name',
      'account_holder',
      'holder',
      'accountHolderName',
      'holder_name',
      'beneficiary_name',
    ]);
    if (holder != null) _accountHolderController.text = holder;

    final account = _resolveVal(data, [
      'account_number',
      'account',
      'iban',
      'accountNumber',
      'account_no',
    ]);
    if (account != null) _accountNumberController.text = account;

    final ifsc = _resolveVal(data, [
      'ifsc_code',
      'ifsc',
      'swift_code',
      'swift',
      'ifscCode',
      'swiftCode',
      'bic',
    ]);
    if (ifsc != null) _ifscController.text = ifsc;

    final genderVal = _resolveVal(data, [
      'gender',
      'gender_name',
      'sex',
    ]);
    if (genderVal != null) {
      if (genderVal == '2' || genderVal.toLowerCase() == 'female') {
        _selectedGender = 'Female';
      } else if (genderVal == '1' || genderVal.toLowerCase() == 'male') {
        _selectedGender = 'Male';
      }
    }

    final img = _resolveVal(data, [
      'image',
      'profile_image',
      'avatar',
      'photo',
      'image_url',
      'profile_photo',
    ]);
    if (img != null) _existingImageUrl = img;

    final proof = _resolveVal(data, [
      'id_proof',
      'idProof',
      'id_proof_url',
      'proof',
      'document',
      'identity_proof',
      'id_document',
    ]);
    if (proof != null) _existingIdProofUrl = proof;

    final addedTime = _resolveVal(data, [
      'formatted_created_on',
      'created_at',
      'created_on',
      'createdOn',
      'date_of_joining',
    ]);
    if (addedTime != null) _addedOnTime = addedTime;
  }

  @override
  void initState() {
    super.initState();
    _fetchCountryCodes();
    if (widget.deliveryBoy != null) {
      final initialData = <String, dynamic>{};
      if (widget.deliveryBoy!.rawJson != null) {
        initialData.addAll(widget.deliveryBoy!.rawJson!);
      }
      final b = widget.deliveryBoy!;
      if (b.name != null) initialData['name'] ??= b.name;
      if (b.countryCodeId != null) initialData['country_code_id'] ??= b.countryCodeId;
      if (b.countryCode != null) initialData['country_code'] ??= b.countryCode;
      if (b.mobile != null) initialData['mobile'] ??= b.mobile;
      if (b.email != null) initialData['email'] ??= b.email;
      if (b.gender != null) initialData['gender'] ??= b.gender;
      if (b.address != null) initialData['address'] ??= b.address;
      if (b.licenseNumber != null) initialData['license_number'] ??= b.licenseNumber;
      if (b.monthlySalary != null) initialData['monthly_salary'] ??= b.monthlySalary;
      if (b.country != null) initialData['country'] ??= b.country;
      if (b.bankName != null) initialData['bank_name'] ??= b.bankName;
      if (b.accountHolderName != null) initialData['account_holder_name'] ??= b.accountHolderName;
      if (b.accountNumber != null) initialData['account_number'] ??= b.accountNumber;
      if (b.ifscCode != null) initialData['ifsc_code'] ??= b.ifscCode;
      if (b.image != null) initialData['image'] ??= b.image;
      if (b.idProof != null) initialData['id_proof'] ??= b.idProof;
      if (b.formattedCreatedOn != null) initialData['formatted_created_on'] ??= b.formattedCreatedOn;
      if (b.createdAt != null) initialData['created_at'] ??= b.createdAt;

      _populateFields(initialData);

      _fetchDeliveryBoyDetails();
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _countryCodeController.dispose();
    _mobileController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    _licenseController.dispose();
    _salaryController.dispose();
    _countryController.dispose();
    _bankNameController.dispose();
    _accountHolderController.dispose();
    _accountNumberController.dispose();
    _ifscController.dispose();
    super.dispose();
  }

  Future<void> _pickImage({required bool isProfile}) async {
    final picker = ImagePicker();
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt, color: colorPrimary),
                title: Text(
                  S.of(context).waterTakeAPhoto,
                  style: appFont('Rubik', fontWeight: FontWeight.w500),
                ),
                onTap: () => Navigator.pop(ctx, ImageSource.camera),
              ),
              ListTile(
                leading: const Icon(Icons.photo_library, color: colorPrimary),
                title: Text(
                  S.of(context).rsChooseFromGallery,
                  style: appFont('Rubik', fontWeight: FontWeight.w500),
                ),
                onTap: () => Navigator.pop(ctx, ImageSource.gallery),
              ),
            ],
          ),
        ),
      ),
    );

    if (source == null) return;
    try {
      final picked = await picker.pickImage(maxWidth: 1600, maxHeight: 1600, source: source, imageQuality: 85);
      // A person's photo and an ID document: crop only, never the product-style
      // enhancement (it would cut the background out of a document).
      final processed = picked == null || !mounted
          ? null
          : await cropAndEnhance(context, picked, enhance: false);
      if (processed != null) {
        setState(() {
          if (isProfile) {
            _imageFile = File(processed.path);
          } else {
            _idProofFile = File(processed.path);
          }
        });
      }
    } catch (e) {
      debugPrint("Error picking image: $e");
    }
  }

  Future<void> _fetchDeliveryBoyDetails() async {
    final userId =
        widget.deliveryBoy?.rawJson?['user_id'] ??
        widget.deliveryBoy?.id ??
        widget.deliveryBoy?.rawJson?['id'] ??
        widget.deliveryBoy?.rawJson?['delivery_staff_id'];
    if (userId == null) return;

    setState(() => _isLoadingDetails = true);

    try {
      final token = await getSavedObject("token");
      if (token != null && token.toString().isNotEmpty) {
        DioClient().updateToken(token.toString());
      }

      final queryParams = <String, dynamic>{"user_id": userId.toString()};

      String base = ApiConfigs.BASE_URL.trim();
      if (base.endsWith('/')) base = base.substring(0, base.length - 1);
      final cleanEndpoint = ApiEndPoints.deliveryBoyDetail.replaceFirst(
        RegExp(r'^/'),
        '',
      );
      final fullUrl = cleanEndpoint.startsWith('vendorapp/')
          ? "$base/$cleanEndpoint"
          : "$base/vendorapp/$cleanEndpoint";

      final headers = <String, dynamic>{
        "Accept": "application/json",
        "Authorization": "Bearer $token",
      };

      debugPrint(
        "==================== GET DELIVERY BOY DETAIL ====================",
      );
      debugPrint("API Call: GET $fullUrl");
      debugPrint("Header: $headers");
      debugPrint("Query Parameters: $queryParams");

      print(
        "==================== GET DELIVERY BOY DETAIL ====================",
      );
      print("API Call: GET $fullUrl");
      print("Header: $headers");
      print("Query Parameters: $queryParams");

      final response = await DioClient().get(
        ApiEndPoints.deliveryBoyDetail,
        query: queryParams,
      );

      debugPrint("Response Status Code: ${response.statusCode}");
      debugPrint("Response Body: ${response.data}");
      debugPrint(
        "=================================================================",
      );

      print("Response Status Code: ${response.statusCode}");
      print("Response Body: ${response.data}");
      print(
        "=================================================================",
      );

      final resData = response.data;
      if (resData is Map &&
          (resData['status'] == true ||
              resData['status'].toString() == 'true')) {
        Map<String, dynamic>? staffData;
        if (resData['data'] is Map &&
            resData['data']['delivery_staff'] is Map) {
          staffData = Map<String, dynamic>.from(
            resData['data']['delivery_staff'] as Map,
          );
        } else if (resData['data'] is Map) {
          staffData = Map<String, dynamic>.from(resData['data'] as Map);
        } else if (resData['delivery_staff'] is Map) {
          staffData = Map<String, dynamic>.from(
            resData['delivery_staff'] as Map,
          );
        }

        final merged = <String, dynamic>{};
        if (widget.deliveryBoy?.rawJson != null) {
          _safeMerge(merged, widget.deliveryBoy!.rawJson!);
        }
        if (resData['data'] is Map) {
          _safeMerge(merged, Map<String, dynamic>.from(resData['data'] as Map));
        }
        if (staffData != null) {
          _safeMerge(merged, staffData);
        }

        if (mounted) {
          setState(() {
            _populateFields(merged);
          });
        }
      }
    } catch (e) {
      debugPrint(
        "==================== GET DELIVERY BOY DETAIL ERROR ====================",
      );
      debugPrint("Error: $e");
      debugPrint(
        "=======================================================================",
      );
      print(
        "==================== GET DELIVERY BOY DETAIL ERROR ====================",
      );
      print("Error: $e");
      print(
        "=======================================================================",
      );
    } finally {
      if (mounted) {
        setState(() => _isLoadingDetails = false);
      }
    }
  }

  Future<void> _onDeleteDeliveryBoy() async {
    final confirmed = await showDialog<bool>(
      context: context,
      barrierColor: const Color(0xFF1A1A1A).withValues(alpha: 0.45),
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        backgroundColor: Colors.white,
        title: Text(
          S.of(context).rsDeleteDeliveryBoy,
          style: appFont('Rubik', 
            fontWeight: FontWeight.w700,
            fontSize: 18,
            color: const Color(0xFF1F2937),
          ),
        ),
        content: Text(
          _nameController.text.trim().isNotEmpty
              ? S.of(context).rsConfirmDeleteDeliveryBoyNamed(
                  _nameController.text.trim(),
                )
              : S.of(context).rsConfirmDeleteDeliveryBoy,
          style: appFont('Rubik', 
            fontSize: 14,
            color: const Color(0xFF6B7280),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(
              S.of(context).cancel,
              style: appFont('Rubik', 
                color: const Color(0xFF6B7280),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(
              S.of(context).delete,
              style: appFont('Rubik', 
                color: const Color(0xFFEF4444),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true) return;
    await _deleteDeliveryBoyApi();
  }

  Future<void> _deleteDeliveryBoyApi() async {
    final userId =
        widget.deliveryBoy?.id ??
        widget.deliveryBoy?.rawJson?['id'] ??
        widget.deliveryBoy?.rawJson?['user_id'];
    if (userId == null) return;

    showLoadingDialog(context);

    try {
      final token = await getSavedObject("token");
      if (token != null && token.toString().isNotEmpty) {
        DioClient().updateToken(token.toString());
      }

      final bodyMap = <String, dynamic>{
        "user_id": userId.toString(),
        "id": userId.toString(),
      };

      String base = ApiConfigs.BASE_URL.trim();
      if (base.endsWith('/')) base = base.substring(0, base.length - 1);
      final cleanEndpoint = ApiEndPoints.deleteDeliveryBoy.replaceFirst(
        RegExp(r'^/'),
        '',
      );
      final fullUrl = cleanEndpoint.startsWith('vendorapp/')
          ? "$base/$cleanEndpoint"
          : "$base/vendorapp/$cleanEndpoint";

      final headers = <String, dynamic>{
        "Accept": "application/json",
        "Authorization": "Bearer $token",
      };

      debugPrint(
        "==================== POST DELETE DELIVERY BOY ====================",
      );
      debugPrint("API Call: POST $fullUrl");
      debugPrint("Header: $headers");
      debugPrint("Request Body: $bodyMap");

      print(
        "==================== POST DELETE DELIVERY BOY ====================",
      );
      print("API Call: POST $fullUrl");
      print("Header: $headers");
      print("Request Body: $bodyMap");

      final response = await DioClient().post(
        ApiEndPoints.deleteDeliveryBoy,
        body: FormData.fromMap(bodyMap),
      );

      debugPrint("Response Status Code: ${response.statusCode}");
      debugPrint("Response Body: ${response.data}");
      debugPrint(
        "==================================================================",
      );

      print("Response Status Code: ${response.statusCode}");
      print("Response Body: ${response.data}");
      print(
        "==================================================================",
      );

      if (mounted) {
        Get.back();
      }

      final resData = response.data;
      final bool isSuccess =
          resData is Map &&
          (resData['status'] == true || resData['status'].toString() == 'true');

      if (isSuccess) {
        final message =
            ApiMessage.local(resData) ??
            S.current.rsDeliveryBoyDeleted;
        if (mounted) {
          showToast(context, message);
          Navigator.of(context).pop(true);
        }
      } else {
        final message = resData is Map
            ? ApiMessage.local(resData) ??
                  S.current.rsFailedDeleteDeliveryBoy
            : S.current.rsFailedDeleteDeliveryBoy;
        if (mounted) {
          showToast(context, message);
        }
      }
    } catch (e) {
      if (mounted) {
        Get.back();
      }
      debugPrint(
        "==================== POST DELETE DELIVERY BOY ERROR ====================",
      );
      debugPrint("Error: $e");
      debugPrint(
        "========================================================================",
      );
      print(
        "==================== POST DELETE DELIVERY BOY ERROR ====================",
      );
      print("Error: $e");
      print(
        "========================================================================",
      );
      if (mounted) {
        showToast(context, friendlyError(e));
      }
    }
  }

  String _getDeliveryBoyUrl() {
    final rawBase = ApiConfigs.BASE_URL.trim();
    String base = rawBase.endsWith('/')
        ? rawBase.substring(0, rawBase.length - 1)
        : rawBase;
    String endpoint = _isEditing
        ? ApiEndPoints.pharmacyUpdateDeliveryBoy.trim()
        : ApiEndPoints.pharmacyAddDeliveryBoys.trim();
    final cleanEndpoint = endpoint.replaceFirst(RegExp(r'^/'), '');
    if (cleanEndpoint.startsWith('vendorapp/')) {
      return '$base/$cleanEndpoint';
    }
    return '$base/vendorapp/$cleanEndpoint';
  }

  String _normalizeDialCode(String raw) {
    final trimmed = raw.trim().replaceAll(' ', '');
    if (trimmed.isEmpty) return '';
    return trimmed.startsWith('+') ? trimmed : '+$trimmed';
  }

  void _syncCountryCodeSelection() {
    if (_countryCodes.isEmpty) return;

    Map<String, dynamic>? matched;
    if (_selectedCountryCodeId != null) {
      for (final item in _countryCodes) {
        if (item['id'] == _selectedCountryCodeId) {
          matched = item;
          break;
        }
      }
    }

    if (matched == null && _countryCodeController.text.trim().isNotEmpty) {
      final raw = _countryCodeController.text.trim();
      final normalized = _normalizeDialCode(raw);
      for (final item in _countryCodes) {
        if (item['code'] == normalized || item['id'].toString() == raw) {
          matched = item;
          break;
        }
      }
    }

    if (matched == null && !_isEditing) {
      for (final item in _countryCodes) {
        if (item['code'] == '+222') {
          matched = item;
          break;
        }
      }
      matched ??= _countryCodes.first;
    }

    if (matched != null) {
      _selectedCountryCodeId = matched['id'] as int;
      _countryCodeController.text = matched['code'] as String;
    }
  }

  Future<void> _fetchCountryCodes() async {
    if (_isLoadingCountryCodes) return;
    setState(() => _isLoadingCountryCodes = true);
    try {
      final response = await DioClient().get(ApiEndPoints.getCountryCodes);
      final body = response.data;
      if (body is Map &&
          (body['status'] == true || body['status']?.toString() == 'true')) {
        final rawList = body['data'] is Map ? body['data']['country_codes'] : null;
        if (rawList is List) {
          final parsed = <Map<String, dynamic>>[];
          for (final item in rawList) {
            if (item is Map) {
              final id = int.tryParse(item['id']?.toString() ?? '');
              final code = item['country_code']?.toString().trim() ?? '';
              if (id != null && code.isNotEmpty) {
                parsed.add({'id': id, 'code': code});
              }
            }
          }
          if (mounted) {
            setState(() {
              _countryCodes = parsed;
              _syncCountryCodeSelection();
            });
          }
        }
      }
    } catch (e) {
      debugPrint("Error fetching country codes: $e");
    } finally {
      if (mounted) {
        setState(() => _isLoadingCountryCodes = false);
      }
    }
  }

  Future<void> _openCountryCodePicker() async {
    FocusScope.of(context).unfocus();
    if (_countryCodes.isEmpty) {
      await _fetchCountryCodes();
    }
    if (!mounted) return;
    if (_countryCodes.isEmpty) {
      showToast(context, S.of(context).rsEnterCountryCode);
      return;
    }

    final searchCtrl = TextEditingController();
    final selected = await showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            final q = searchCtrl.text.trim().toLowerCase();
            final filtered = q.isEmpty
                ? _countryCodes
                : _countryCodes
                    .where((c) => (c['code'] as String).toLowerCase().contains(q))
                    .toList();
            return SafeArea(
              child: SizedBox(
                height: MediaQuery.of(ctx).size.height * 0.55,
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              S.of(context).rsCode,
                              style: appFont(
                                'Rubik',
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF1F2937),
                              ),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.close, size: 20),
                            onPressed: () => Navigator.pop(ctx),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: TextField(
                        controller: searchCtrl,
                        onChanged: (_) => setModalState(() {}),
                        keyboardType: TextInputType.phone,
                        decoration: InputDecoration(
                          hintText: '+222',
                          prefixIcon: const Icon(Icons.search, size: 18),
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Expanded(
                      child: ListView.builder(
                        itemCount: filtered.length,
                        itemBuilder: (_, idx) {
                          final item = filtered[idx];
                          final isSelected = item['id'] == _selectedCountryCodeId;
                          return ListTile(
                            dense: true,
                            title: Directionality(
                              textDirection: TextDirection.ltr,
                              child: Text(
                                item['code'] as String,
                                style: appFont(
                                  'Rubik',
                                  fontSize: 15,
                                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                                  color: isSelected ? colorPrimary : Colors.black87,
                                ),
                              ),
                            ),
                            trailing: isSelected
                                ? const Icon(Icons.check, color: colorPrimary, size: 18)
                                : null,
                            onTap: () => Navigator.pop(ctx, item),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
    unawaited(
      Future<void>.delayed(const Duration(milliseconds: 350), searchCtrl.dispose),
    );

    if (selected != null && mounted) {
      setState(() {
        _selectedCountryCodeId = selected['id'] as int;
        _countryCodeController.text = selected['code'] as String;
      });
    }
  }

  Future<void> _submit() async {
    final name = _nameController.text.trim();
    if (_selectedCountryCodeId == null && _countryCodes.isEmpty) {
      await _fetchCountryCodes();
    }
    _syncCountryCodeSelection();
    if (!mounted) return;

    final countryCodeId = _selectedCountryCodeId;
    final countryCodeText = _countryCodeController.text.trim();
    final mobile = _mobileController.text.trim().replaceAll(RegExp(r'\s+'), '');
    final email = _emailController.text.trim();
    final address = _addressController.text.trim();
    final monthlySalary = _salaryController.text.trim();
    final bankName = _bankNameController.text.trim();
    final accountHolderName = _accountHolderController.text.trim();
    final accountNumber = _accountNumberController.text.trim();
    final ifscCode = _ifscController.text.trim();
    final country = _countryController.text.trim();
    final licenseNumber = _licenseController.text.trim();

    if (name.isEmpty) {
      showToast(context, S.of(context).rsEnterName);
      return;
    }
    if (name.length < 3) {
      showToast(context, S.of(context).rsNameMin3);
      return;
    }
    if (countryCodeId == null) {
      showToast(context, S.of(context).rsEnterCountryCode);
      return;
    }
    if (mobile.isEmpty) {
      showToast(context, S.of(context).rsEnterMobile);
      return;
    }
    // The delivery app logs in with +222 and exactly 8 digits; a number of
    // another length could be saved here but never receive a login code.
    if (_normalizeDialCode(countryCodeText) == '+222' &&
        !RegExp(r'^\d{8}$').hasMatch(mobile)) {
      showToast(context, S.of(context).rsMauritaniaMobile8Digits);
      return;
    }
    if (email.isEmpty) {
      showToast(context, S.of(context).rsEnterEmail);
      return;
    }
    if (_selectedGender == null) {
      showToast(context, S.of(context).rsSelectGender);
      return;
    }
    if (address.isEmpty) {
      showToast(context, S.of(context).rsEnterAddress);
      return;
    }
    if (address.length < 3) {
      showToast(context, S.of(context).rsAddressMin3);
      return;
    }
    if (!_isEditing && _imageFile == null) {
      showToast(context, S.of(context).rsSelectProfileImage);
      return;
    }
    if (!_isEditing && _idProofFile == null) {
      showToast(context, S.of(context).rsSelectIdProof);
      return;
    }
    if (monthlySalary.isEmpty) {
      showToast(context, S.of(context).rsEnterMonthlySalary);
      return;
    }
    if (bankName.isEmpty) {
      showToast(context, S.of(context).rsEnterBankName);
      return;
    }
    if (accountHolderName.isEmpty) {
      showToast(context, S.of(context).rsEnterAccountHolderName);
      return;
    }
    if (accountNumber.isEmpty) {
      showToast(context, S.of(context).rsEnterAccountNumber);
      return;
    }

    final cleanAccountNumber = accountNumber.trim().toUpperCase().replaceAll(' ', '');

    if (ifscCode.isEmpty) {
      showToast(context, S.of(context).rsEnterIfscSwift);
      return;
    }

    final cleanIfsc = ifscCode.trim().toUpperCase().replaceAll(' ', '');

    if (country.isEmpty) {
      showToast(context, S.of(context).rsEnterCountry);
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final token = await getSavedObject("token");
      if (token != null && token.toString().isNotEmpty) {
        DioClient().updateToken(token.toString());
      }

      final genderVal = _selectedGender == 'Female' ? '2' : '1';

      final Map<String, dynamic> formMap = {
        "name": name,
        "country_code": countryCodeId.toString(),
        "country_code_id": countryCodeId.toString(),
        "gender": genderVal,
        "address": address,
        "account_holder_name": accountHolderName,
        "country": country,
        "bank_name": bankName,
        "monthly_salary": monthlySalary,
        "mobile": mobile,
        "email": email,
        "account_number": cleanAccountNumber,
        "ifsc_code": cleanIfsc,
        "license_number": licenseNumber,
        "salary": monthlySalary,
        "bank": bankName,
        "holder": accountHolderName,
        "account": cleanAccountNumber,
        "ifsc": cleanIfsc,
        "license": licenseNumber,
      };

      if (_isEditing) {
        final userId =
            widget.deliveryBoy?.rawJson?['user_id'] ??
            widget.deliveryBoy?.id ??
            widget.deliveryBoy?.rawJson?['id'] ??
            widget.deliveryBoy?.rawJson?['delivery_staff_id'];
        if (userId != null) {
          formMap["user_id"] = userId.toString();
        }
      }

      if (_imageFile != null) {
        final imgName = _imageFile!.path.split(RegExp(r'[/\\]')).last;
        formMap["image"] = await MultipartFile.fromFile(
          _imageFile!.path,
          filename: imgName,
        );
      }

      if (_idProofFile != null) {
        final idName = _idProofFile!.path.split(RegExp(r'[/\\]')).last;
        formMap["id_proof"] = await MultipartFile.fromFile(
          _idProofFile!.path,
          filename: idName,
        );
      }

      final formData = FormData.fromMap(formMap);
      final url = _getDeliveryBoyUrl();
      final endpoint = _isEditing
          ? ApiEndPoints.pharmacyUpdateDeliveryBoy
          : ApiEndPoints.pharmacyAddDeliveryBoys;
      final actionLabel = _isEditing ? "UPDATE" : "ADD";

      debugPrint(
        "==================== POST $actionLabel DELIVERY BOY ====================",
      );
      debugPrint("API Call: POST $url");
      debugPrint("Endpoint: $endpoint");
      debugPrint(
        "FormData fields: user_id: ${formMap['user_id']}, name: $name, country_code: $countryCodeId ($countryCodeText), mobile: $mobile, email: $email, gender: $genderVal, address: $address, salary: $monthlySalary, bank: $bankName, account: $cleanAccountNumber, ifsc: $cleanIfsc, holder: $accountHolderName, country: $country, license: $licenseNumber, image: ${_imageFile?.path}, id_proof: ${_idProofFile?.path}",
      );

      print(
        "==================== POST $actionLabel DELIVERY BOY ====================",
      );
      print("API Call: POST $url");
      print("Endpoint: $endpoint");
      print(
        "FormData fields: user_id: ${formMap['user_id']}, name: $name, country_code: $countryCodeId ($countryCodeText), mobile: $mobile, email: $email, gender: $genderVal, address: $address, salary: $monthlySalary, bank: $bankName, account: $cleanAccountNumber, ifsc: $cleanIfsc, holder: $accountHolderName, country: $country, license: $licenseNumber, image: ${_imageFile?.path}, id_proof: ${_idProofFile?.path}",
      );

      final response = await DioClient().post(endpoint, body: formData);

      debugPrint("Response Status Code: ${response.statusCode}");
      debugPrint("Response Body: ${response.data}");
      debugPrint(
        "===============================================================",
      );

      print("Response Status Code: ${response.statusCode}");
      print("Response Body: ${response.data}");
      print("===============================================================");

      final resData = response.data;
      final bool isSuccess =
          resData is Map &&
          (resData['status'] == true || resData['status'].toString() == 'true');

      if (isSuccess) {
        HapticFeedback.lightImpact();
        if (mounted) {
          final defaultMsg = _isEditing
              ? S.of(context).rsDeliveryBoyUpdated
              : S.of(context).rsDeliveryBoyAdded;
          final message = ApiMessage.local(resData) ?? defaultMsg;
          try {
            showToast(context, message);
          } catch (_) {}
          Navigator.of(context).pop(true);
        }
      } else {
        if (mounted) {
          final defaultMsg = _isEditing
              ? S.of(context).rsFailedUpdateDeliveryBoy
              : S.of(context).rsFailedAddDeliveryBoy;
          final message = resData is Map
              ? ApiMessage.local(resData) ?? defaultMsg
              : defaultMsg;
          try {
            showToast(context, message);
          } catch (_) {}
        }
      }
    } catch (e) {
      final actionLabel = _isEditing ? "UPDATE" : "ADD";
      debugPrint(
        "==================== POST $actionLabel DELIVERY BOY ERROR ====================",
      );
      debugPrint("Error: $e");
      debugPrint(
        "=====================================================================",
      );

      print(
        "==================== POST $actionLabel DELIVERY BOY ERROR ====================",
      );
      print("Error: $e");
      print(
        "=====================================================================",
      );

      if (mounted) {
        try {
          showToast(context, friendlyError(e));
        } catch (_) {}
      }
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: const Color(0xFFFFF7F3),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        titleSpacing: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios,
            color: Color(0xFF333E63),
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _isEditing
                  ? S.of(context).rsUpdateDeliveryBoy
                  : S.of(context).waterAddDeliveryBoy,
              style: appFont('Rubik', 
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF333E63),
              ),
            ),
            if (_isEditing && _addedOnTime != null && _addedOnTime!.isNotEmpty)
              Text(
                S.of(context).rsAddedOn(_addedOnTime!),
                style: appFont('Rubik', 
                  fontSize: 11,
                  fontWeight: FontWeight.w400,
                  color: const Color(0xFF94A3B8),
                ),
              ),
          ],
        ),
        actions: [
          if (_isEditing && _canDelete)
            PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert, color: Color(0xFF333E63)),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              color: Colors.white,
              elevation: 4,
              onSelected: (value) {
                if (value == 'delete') {
                  _onDeleteDeliveryBoy();
                }
              },
              itemBuilder: (ctx) => [
                PopupMenuItem<String>(
                  value: 'delete',
                  child: Row(
                    children: [
                      const Icon(
                        Icons.delete_outline_rounded,
                        color: Color(0xFFEF4444),
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        S.of(context).delete,
                        style: appFont('Rubik', 
                          color: const Color(0xFFEF4444),
                          fontWeight: FontWeight.w500,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1.0),
          child: Divider(color: Colors.grey.withOpacity(0.1), height: 1),
        ),
      ),
      body: _isLoadingDetails
          ? const Center(child: AppLoader())
          : SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: screenWidth * 0.05,
                vertical: 20,
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Section: Personal Information
                    _buildSectionHeader(S.of(context).rsPersonalInformation),
                    const SizedBox(height: 14),

                    _buildLabel('${S.of(context).rsDeliveryBoyName} *'),
                    const SizedBox(height: 8),
                    _buildTextField(
                      _nameController,
                      S.of(context).rsEnterDeliveryBoyNameHint,
                    ),
                    const SizedBox(height: 16),

                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: 96,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildLabel('${S.of(context).rsCode} *'),
                              const SizedBox(height: 8),
                              _buildCountryCodeSelector(),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildLabel('${S.of(context).rsMobileNumber} *'),
                              const SizedBox(height: 8),
                              _buildTextField(
                                _mobileController,
                                S.of(context).rsEnterMobileHint,
                                keyboardType: TextInputType.phone,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    _buildLabel('${S.of(context).rsEmailAddress} *'),
                    const SizedBox(height: 8),
                    _buildTextField(
                      _emailController,
                      S.of(context).rsEnterEmailHint,
                      keyboardType: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: 16),

                    _buildLabel('${S.of(context).rsGender} *'),
                    const SizedBox(height: 8),
                    _buildGenderDropdown(),
                    const SizedBox(height: 16),

                    _buildLabel('${S.of(context).address} *'),
                    const SizedBox(height: 8),
                    _buildTextField(
                      _addressController,
                      S.of(context).rsEnterAddressHint,
                      maxLines: 2,
                    ),
                    const SizedBox(height: 16),

                    _buildLabel(S.of(context).rsLicenseNumberOptional),
                    const SizedBox(height: 8),
                    _buildTextField(
                      _licenseController,
                      S.of(context).rsEnterLicenseHint,
                    ),
                    const SizedBox(height: 24),

                    // Section: Documents
                    _buildSectionHeader(S.of(context).rsDocuments),
                    const SizedBox(height: 14),

                    Row(
                      children: [
                        Expanded(
                          child: _buildUploadCard(
                            label: '${S.of(context).rsProfilePhoto} *',
                            file: _imageFile,
                            existingUrl: _existingImageUrl,
                            onTap: () => _pickImage(isProfile: true),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: _buildUploadCard(
                            label: '${S.of(context).rsIdProof} *',
                            file: _idProofFile,
                            existingUrl: _existingIdProofUrl,
                            onTap: () => _pickImage(isProfile: false),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Section: Employment & Bank Information
                    _buildSectionHeader(S.of(context).rsEmploymentBankInfo),
                    const SizedBox(height: 14),

                    _buildLabel('${S.of(context).rsMonthlySalary} *'),
                    const SizedBox(height: 8),
                    _buildTextField(
                      _salaryController,
                      S.of(context).rsEnterSalaryHint,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                    ),
                    const SizedBox(height: 16),

                    _buildLabel('${S.of(context).rsCountry} *'),
                    const SizedBox(height: 8),
                    _buildTextField(
                      _countryController,
                      S.of(context).rsEnterCountryHint,
                    ),
                    const SizedBox(height: 16),

                    _buildLabel('${S.of(context).bankName} *'),
                    const SizedBox(height: 8),
                    _buildTextField(
                      _bankNameController,
                      S.of(context).rsEnterBankNameHint,
                    ),
                    const SizedBox(height: 16),

                    _buildLabel('${S.of(context).rsAccountHolderName} *'),
                    const SizedBox(height: 8),
                    _buildTextField(
                      _accountHolderController,
                      S.of(context).rsEnterHolderHint,
                    ),
                    const SizedBox(height: 16),

                    _buildLabel('${S.of(context).accountNumber} *'),
                    const SizedBox(height: 8),
                    _buildTextField(
                      _accountNumberController,
                      S.of(context).rsEnterAccountIbanHint,
                      keyboardType: TextInputType.text,
                      textCapitalization: TextCapitalization.characters,
                    ),
                    const SizedBox(height: 16),

                    _buildLabel('${S.of(context).rsIfscSwiftCode} *'),
                    const SizedBox(height: 8),
                    _buildTextField(
                      _ifscController,
                      S.of(context).rsEnterSwiftHint,
                      textCapitalization: TextCapitalization.characters,
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
      bottomNavigationBar: Container(
        padding: EdgeInsets.fromLTRB(
          screenWidth * 0.05,
          10,
          screenWidth * 0.05,
          MediaQuery.of(context).padding.bottom + 20,
        ),
        color: Colors.white,
        child: Row(
          children: [
            Expanded(
              child: SizedBox(
                height: 48,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFF3F4F6),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: Text(
                    S.of(context).cancel,
                    style: appFont('Rubik', 
                      color: const Color(0xFF374151),
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: SizedBox(
                height: 48,
                child: ElevatedButton(
                  onPressed: (_isSubmitting || _isLoadingDetails)
                      ? null
                      : _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: colorPrimary,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: _isSubmitting
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          _isEditing
                              ? S.of(context).update
                              : S.of(context).waterAddDeliveryBoy,
                          style: appFont('Rubik', 
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: appFont('Rubik', 
        fontSize: 15,
        fontWeight: FontWeight.w700,
        color: const Color(0xFF1F2937),
      ),
    );
  }

  Widget _buildLabel(String label) {
    return Text(
      label,
      style: appFont('Rubik', 
        fontSize: 13,
        fontWeight: FontWeight.w500,
        color: const Color(0xFF333E63),
      ),
    );
  }

  Widget _buildCountryCodeSelector() {
    final displayText = _countryCodeController.text.trim();
    return InkWell(
      onTap: _openCountryCodePicker,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        height: 50,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE5E7EB)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Directionality(
                textDirection: TextDirection.ltr,
                child: Text(
                  displayText.isNotEmpty
                      ? _normalizeDialCode(displayText)
                      : S.of(context).rsCode,
                  overflow: TextOverflow.ellipsis,
                  style: appFont(
                    'Rubik',
                    fontSize: displayText.isNotEmpty ? 14 : 13,
                    color: displayText.isNotEmpty
                        ? Colors.black
                        : const Color(0xFF9CA3AF),
                  ),
                ),
              ),
            ),
            if (_isLoadingCountryCodes)
              const SizedBox(
                width: 14,
                height: 14,
                child: CircularProgressIndicator(strokeWidth: 1.8),
              )
            else
              const Icon(
                Icons.keyboard_arrow_down_rounded,
                size: 18,
                color: Color(0xFF6B7280),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController controller,
    String hintText, {
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
    TextCapitalization textCapitalization = TextCapitalization.none,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      textCapitalization: textCapitalization,
      maxLines: maxLines,
      style: appFont('Rubik', fontSize: 14, color: Colors.black),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: appFont('Rubik', 
          fontSize: 13,
          color: const Color(0xFF9CA3AF),
          fontWeight: FontWeight.w400,
        ),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: colorPrimary, width: 1.5),
        ),
      ),
    );
  }

  Widget _buildGenderDropdown() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _selectedGender,
          hint: Text(
            S.of(context).rsSelectGenderHint,
            style: appFont('Rubik', 
              fontSize: 14,
              color: const Color(0xFF9CA3AF),
            ),
          ),
          isExpanded: true,
          items: _genderOptions
              .map(
                (item) => DropdownMenuItem<String>(
                  value: item,
                  child: Text(
                    item == 'Female'
                        ? S.of(context).rsFemale
                        : S.of(context).rsMale,
                    style: appFont('Rubik', 
                      fontSize: 14,
                      color: const Color(0xFF1F2937),
                    ),
                  ),
                ),
              )
              .toList(),
          onChanged: (value) {
            setState(() {
              _selectedGender = value;
            });
          },
        ),
      ),
    );
  }

  Widget _buildUploadCard({
    required String label,
    required File? file,
    String? existingUrl,
    required VoidCallback onTap,
  }) {
    final bool hasFile = file != null;
    final bool hasExisting =
        !hasFile && existingUrl != null && existingUrl.isNotEmpty;
    final bool isHighlighted = hasFile || hasExisting;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 120,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isHighlighted ? colorPrimary : const Color(0xFFE5E7EB),
            width: isHighlighted ? 1.5 : 1.0,
          ),
        ),
        child: hasFile
            ? Stack(
                fit: StackFit.expand,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(11),
                    child: Image.file(file, fit: BoxFit.cover),
                  ),
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      color: Colors.black.withOpacity(0.5),
                      child: Text(
                        S.of(context).change,
                        textAlign: TextAlign.center,
                        style: appFont('Rubik', 
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              )
            : hasExisting
            ? Stack(
                fit: StackFit.expand,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(11),
                    child: AppNetworkImage(
                      existingUrl.startsWith('http')
                          ? existingUrl
                          : ApiConfigs.IMAGE_URL + existingUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (ctx, err, stack) => const Center(
                        child: Icon(Icons.person, color: Colors.grey, size: 40),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      color: Colors.black.withOpacity(0.5),
                      child: Text(
                        S.of(context).change,
                        textAlign: TextAlign.center,
                        style: appFont('Rubik', 
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: const BoxDecoration(
                      color: Color(0xFFFFF0EB),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.cloud_upload_outlined,
                      color: colorPrimary,
                      size: 20,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    label,
                    textAlign: TextAlign.center,
                    style: appFont('Rubik', 
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFF4B5563),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    S.of(context).rsUploadLimitHint,
                    style: appFont('Rubik', 
                      fontSize: 10,
                      color: const Color(0xFF9CA3AF),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
