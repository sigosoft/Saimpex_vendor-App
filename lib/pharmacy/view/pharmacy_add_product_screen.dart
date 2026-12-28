import 'package:saimpex_vendor/utils/photo_flow.dart';
import 'package:saimpex_vendor/resources/fonts.dart';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show ScrollCacheExtent;
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:image_picker/image_picker.dart';
import 'package:saimpex_vendor/configs/ApiConfigs.dart';
import 'package:saimpex_vendor/configs/Dioclient.dart';
import 'package:saimpex_vendor/generated/l10n.dart';
import 'package:saimpex_vendor/pharmacy/model/pharmacy_product_form.dart';
import 'package:saimpex_vendor/pharmacy/view/generic_equivalent_sheet.dart';
import 'package:saimpex_vendor/utils/app_error.dart';
import 'package:saimpex_vendor/utils/utils.dart';
import 'package:saimpex_vendor/utils/widgets/barcode_scan_page.dart';
import 'package:saimpex_vendor/utils/widgets/app_network_image.dart';

/// The app's translation of a common Category / Form / Unit name the server
/// sends in English only. Anything else is shown as it came.
String pharmacyOptionLabel(BuildContext context, String value) {
  final s = S.of(context);
  switch (value.trim().toLowerCase()) {
    case 'analgesics & antipyretics':
      return s.pharmacyInvCategoryAnalgesics;
    case 'medical devices':
      return s.pharmacyInvCategoryMedicalDevices;
    case 'vitamins':
      return s.pharmacyInvCategoryVitamins;
    case 'tablet':
      return s.pharmacyInvFormTablet;
    case 'capsule':
      return s.pharmacyInvFormCapsule;
    case 'syrup':
      return s.pharmacyInvFormSyrup;
    case 'device':
      return s.pharmacyInvFormDevice;
    case 'strip':
      return s.pharmacyInvUnitStrip;
    case 'box':
      return s.pharmacyInvUnitBox;
    case 'bottle':
      return s.pharmacyInvUnitBottle;
    case 'piece':
      return s.pharmacyInvUnitPiece;
    default:
      return value;
  }
}

class PharmacyAddProductScreen extends StatefulWidget {
  const PharmacyAddProductScreen({
    super.key,
    this.isEdit = false,
    this.initialData,
    this.loadOptions,
  });

  final bool isEdit;
  final Map<String, dynamic>? initialData;

  /// Tests only: the categories and the forms / units instead of the API.
  final Future<(List<PharmacyOption>, List<PharmacyOption>)> Function()?
  loadOptions;

  static const Color orange = Color(0xFFFF5216);
  static const Color ink = Color(0xFF111827);
  static const Color grey = Color(0xFF9CA3AF);
  static const Color field = Color(0xFFF3F4F6);

  @override
  State<PharmacyAddProductScreen> createState() =>
      _PharmacyAddProductScreenState();
}

class _PharmacyAddProductScreenState extends State<PharmacyAddProductScreen> {
  final _name = TextEditingController();
  final _expiry = TextEditingController();
  final _barcode = TextEditingController();
  final _description = TextEditingController();
  final _selling = TextEditingController();
  final _offer = TextEditingController();
  final _stock = TextEditingController();
  final _lowStock = TextEditingController();

  /// Active ingredient (API §6.36), saved on the product with
  /// `pharmacyProductFields`; loaded from `pharmacyMenuDetails` when editing.
  final _genericName = TextEditingController();
  String _initialGenericName = '';
  int? _menuId;

  /// Generic equivalent (API doc §6.55, backend #130): another product,
  /// possibly from another pharmacy. Null = no link.
  Map<String, dynamic>? _generic;
  int? _initialGenericId;

  String? _category;
  String? _form;
  String? _dosage;
  String? _unit;
  bool _prescription = false;
  final List<String> _existingImages = [];
  final List<XFile> _selectedImages = [];

  int? _itemId;
  bool _isSubmitting = false;

  /// Picked in this form; null = not picked (new) or unchanged (edit, where
  /// [_category] / [_form] / [_unit] hold the saved names).
  PharmacyOption? _pickedCategory;
  PharmacyOption? _pickedForm;
  PharmacyOption? _pickedUnit;
  List<PharmacyOption> _categories = const [];
  List<PharmacyOption> _attributes = const [];
  bool _loadingOptions = false;

  final Map<PharmacyField, String> _errors = {};
  final Map<PharmacyField, GlobalKey> _fieldKeys = {
    for (final f in PharmacyField.values) f: GlobalKey(),
  };

  Future<(List<PharmacyOption>, List<PharmacyOption>)> _fetchOptions() async {
    final token = (await getSavedObject("token"))?.toString() ?? "";
    if (token.isNotEmpty) DioClient().updateToken(token);
    final replies = await Future.wait([
      DioClient().get(ApiEndPoints.getPharmacyCategories),
      DioClient().get(ApiEndPoints.getPharmacyAttributes),
    ]);
    return (
      PharmacyOption.listOf(replies[0].data),
      PharmacyOption.listOf(replies[1].data),
    );
  }

  /// The server's own category / form / unit lists. The ids differ per
  /// server and it refuses any other id, so they are never written here.
  Future<void> _loadOptions() async {
    if (_loadingOptions) return;
    setState(() => _loadingOptions = true);
    try {
      final (categories, attributes) =
          await (widget.loadOptions ?? _fetchOptions)();
      if (!mounted) return;
      setState(() {
        _categories = categories;
        _attributes = attributes;
      });
    } catch (e) {
      debugPrint('pharmacy lookups: $e');
      if (mounted) Fluttertoast.showToast(msg: friendlyError(e));
    } finally {
      if (mounted) setState(() => _loadingOptions = false);
    }
  }

  List<PharmacyOption> _attributesOf(String kind) => [
    for (final a in _attributes)
      if (a.kind == kind) a,
  ];

  String _optionLabel(PharmacyOption o) =>
      o.translated(Localizations.localeOf(context).languageCode) ??
      pharmacyOptionLabel(context, o.nameEn);

  String? _shownLabel(PharmacyOption? picked, String? saved) {
    if (picked != null) return _optionLabel(picked);
    return saved == null || saved.isEmpty
        ? null
        : pharmacyOptionLabel(context, saved);
  }

  String? get _unitLabel => _shownLabel(_pickedUnit, _unit);

  void _clearError(PharmacyField field) {
    if (_errors.containsKey(field)) setState(() => _errors.remove(field));
  }

  String _errorText(PharmacyFieldError e) {
    final s = S.of(context);
    return switch (e) {
      PharmacyFieldError.imageRequired => s.waterPleaseSelectProductImage,
      PharmacyFieldError.categoryRequired => s.pharmacyErrCategory,
      PharmacyFieldError.nameRequired => s.waterPleaseEnterProductName,
      PharmacyFieldError.expiryInvalid => s.pharmacyErrExpiry,
      PharmacyFieldError.priceInvalid ||
      PharmacyFieldError.offerInvalid => s.pharmacyErrPrice,
      PharmacyFieldError.offerAbovePrice => s.pharmacyErrOfferAbovePrice,
      PharmacyFieldError.stockInvalid => s.pharmacyErrStock,
      PharmacyFieldError.stockWholeNumber ||
      PharmacyFieldError.lowStockInvalid => s.pharmacyErrWholeNumber,
      PharmacyFieldError.lowStockNotBelowStock => s.pharmacyErrLowStock,
    };
  }

  /// Shows each message under its field, scrolls to the first one and says
  /// it in a toast too.
  void _showErrors(Map<PharmacyField, String> errors) {
    setState(() {
      _errors
        ..clear()
        ..addAll(errors);
    });
    final first = PharmacyField.values.firstWhere(errors.containsKey);
    Fluttertoast.showToast(msg: errors[first]!);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctx = _fieldKeys[first]?.currentContext;
      if (ctx != null && ctx.mounted) {
        Scrollable.ensureVisible(
          ctx,
          alignment: 0.3,
          duration: const Duration(milliseconds: 250),
        );
      }
    });
  }

  /// Puts the server's refusal under its fields; false when it names none of
  /// them (the caller then shows the plain message).
  bool _showServerErrors(DioException? e) {
    final status = e?.response?.statusCode ?? 0;
    if (e == null || !mounted || status < 400 || status >= 500) return false;
    final body = e.response?.data;
    final message = body is Map ? body['message'] : null;
    if (message is String && message.toLowerCase().contains('serial number')) {
      _showErrors({
        PharmacyField.barcode: S.of(context).pharmacyErrBarcodeUsed,
      });
      return true;
    }
    final errors = <PharmacyField, String>{};
    serverFieldErrors(body).forEach((key, text) {
      final field = pharmacyFieldOf(key);
      if (field != null) errors.putIfAbsent(field, () => text);
    });
    if (errors.isEmpty) return false;
    _showErrors(errors);
    return true;
  }

  /// Edit: read the product's generic name (`pharmacyMenuDetails`, §6.36).
  Future<void> _loadGenericName() async {
    final menuId = _menuId;
    if (menuId == null) return;
    try {
      final res = await DioClient().get(
        ApiEndPoints.pharmacyMenuDetails,
        query: {'pharmacy_menu_id': menuId},
      );
      final data = res.data is Map ? res.data['data'] : null;
      final menu = data is Map ? data['pharmacy_menu'] : null;
      final name = menu is Map ? (menu['generic_name'] ?? '').toString() : '';
      final eq = menu is Map ? menu['generic_equivalent'] : null;
      if (!mounted) return;
      _initialGenericName = name;
      if (_genericName.text.isEmpty) _genericName.text = name;
      setState(() {
        _generic = eq is Map ? Map<String, dynamic>.from(eq) : null;
        _initialGenericId = int.tryParse(
          _generic?['menu_id']?.toString() ?? '',
        );
      });
    } catch (e) {
      debugPrint('pharmacyMenuDetails: $e');
    }
  }

  /// After add: the new variant's product id (`pharmacyMenuItemDetail`).
  Future<int?> _menuIdOfItem(dynamic itemId) async {
    try {
      final res = await DioClient().get(
        ApiEndPoints.pharmacyMenuItemDetail,
        query: {'item_id': itemId},
      );
      final data = res.data is Map ? res.data['data'] : null;
      final item = data is Map
          ? (data['item'] ?? data['pharmacy_menu_item'] ?? data)
          : null;
      return item is Map
          ? int.tryParse(item['menu_id']?.toString() ?? '')
          : null;
    } catch (e) {
      debugPrint('pharmacyMenuItemDetail: $e');
      return null;
    }
  }

  int? get _genericId => int.tryParse(_generic?['menu_id']?.toString() ?? '');

  bool get _hasGenericFields =>
      _genericName.text.trim().isNotEmpty || _genericId != null;

  /// Saves the generic name and the generic equivalent when they changed
  /// (`POST pharmacyProductFields`, §6.36 / §6.55). Empty / null clears.
  Future<void> _saveGenericName(int? menuId) async {
    final name = _genericName.text.trim();
    final nameChanged = name != _initialGenericName.trim();
    final linkChanged = _genericId != _initialGenericId;
    if (menuId == null || (!nameChanged && !linkChanged)) return;
    try {
      await DioClient().post(
        ApiEndPoints.pharmacyProductFields,
        body: {
          'menu_id': menuId,
          if (nameChanged) 'generic_name': name,
          if (linkChanged) 'generic_menu_id': _genericId,
        },
      );
    } catch (e) {
      Fluttertoast.showToast(msg: friendlyError(e));
    }
  }

  @override
  void initState() {
    super.initState();
    _loadOptions();
    if (widget.isEdit && widget.initialData != null) {
      final d = widget.initialData!;
      _itemId = int.tryParse(
        d['id']?.toString() ?? d['item_id']?.toString() ?? '',
      );

      _menuId = int.tryParse(d['menu_id']?.toString() ?? '');
      _loadGenericName();

      _name.text =
          d['name']?.toString() ??
          d['menu_name_en']?.toString() ??
          d['menu_name']?.toString() ??
          '';
      _expiry.text = d['expiry_date']?.toString() ?? '';

      final rawBarcode =
          d['barcode']?.toString() ?? d['serial_number']?.toString() ?? '';
      _barcode.text =
          (rawBarcode == 'null' || rawBarcode == '-' || rawBarcode == '—')
          ? ''
          : rawBarcode;

      _description.text =
          d['description']?.toString() ??
          d['description_en']?.toString() ??
          d['form_details']?.toString() ??
          '';

      _selling.text =
          d['price']?.toString() ??
          d['mrp']?.toString() ??
          d['selling_price']?.toString() ??
          '';
      _offer.text =
          d['discount_price']?.toString() ??
          d['offer_price']?.toString() ??
          d['price']?.toString() ??
          '';
      // 0 means no offer.
      if (num.tryParse(_offer.text) == 0) _offer.clear();
      _stock.text = d['stock']?.toString() ?? '';
      _lowStock.text = d['low_stock_alert']?.toString() ?? '';

      _category =
          d['category_name']?.toString() ?? d['menu_category_name']?.toString();

      _form =
          d['form_name']?.toString() ??
          d['form']?.toString() ??
          d['attribute_value']?.toString();

      final rawDosage = d['dosage']?.toString();
      _dosage =
          (rawDosage != null && rawDosage.isNotEmpty && rawDosage != 'null')
          ? (rawDosage.toLowerCase().endsWith('mg')
                ? rawDosage
                : '${rawDosage}mg')
          : null;

      _unit =
          d['unit_name']?.toString() ??
          d['stock_unit']?.toString() ??
          d['attribute_value']?.toString();

      _prescription =
          d['prescription_required'] == 1 ||
          d['prescription_required'] == '1' ||
          d['prescription_required'] == true;

      void appendImg(dynamic img) {
        if (img == null) return;
        final p = (img is Map ? img['image']?.toString() : img.toString())
            ?.trim();
        if (p != null &&
            p.isNotEmpty &&
            p != 'null' &&
            !_existingImages.contains(p)) {
          _existingImages.add(p);
        }
      }

      if (d['menu_image'] != null) {
        appendImg(d['menu_image']);
      }
      if (d['images'] is List) {
        for (final img in (d['images'] as List)) {
          appendImg(img);
        }
      }
      if (d['image_items'] is List) {
        for (final img in (d['image_items'] as List)) {
          appendImg(img);
        }
      }
    } else {
      _selling.clear();
      _offer.clear();
      _stock.clear();
      _lowStock.clear();
      _form = null;
      _unit = null;
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _expiry.dispose();
    _barcode.dispose();
    _description.dispose();
    _genericName.dispose();
    _selling.dispose();
    _offer.dispose();
    _stock.dispose();
    _lowStock.dispose();
    super.dispose();
  }

  Future<void> _scanBarcode() async {
    final code = await Navigator.of(context).push<String>(
      MaterialPageRoute<String>(builder: (_) => const BarcodeScanPage()),
    );
    if (!mounted || code == null || code.isEmpty) return;
    setState(() => _barcode.text = code);
  }

  Future<void> _pickImages() async {
    final picker = ImagePicker();
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sc) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                S.of(context).waterSelectImageSource,
                style: appFont(
                  'Inter',
                  color: const Color(0xFF1F2937),
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 16),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFEBE4),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.camera_alt_outlined,
                    color: PharmacyAddProductScreen.orange,
                    size: 22,
                  ),
                ),
                title: Text(
                  S.of(context).camera,
                  style: appFont(
                    'Inter',
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                    color: const Color(0xFF1F2937),
                  ),
                ),
                subtitle: Text(
                  S.of(context).waterTakeAPhoto,
                  style: appFont(
                    'Inter',
                    fontSize: 12,
                    color: const Color(0xFF6B7280),
                  ),
                ),
                onTap: () => Navigator.of(sc).pop(ImageSource.camera),
              ),
              const SizedBox(height: 8),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFEBE4),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.photo_library_outlined,
                    color: PharmacyAddProductScreen.orange,
                    size: 22,
                  ),
                ),
                title: Text(
                  S.of(context).gallery,
                  style: appFont(
                    'Inter',
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                    color: const Color(0xFF1F2937),
                  ),
                ),
                subtitle: Text(
                  S.of(context).waterPickImagesFromGallery,
                  style: appFont(
                    'Inter',
                    fontSize: 12,
                    color: const Color(0xFF6B7280),
                  ),
                ),
                onTap: () => Navigator.of(sc).pop(ImageSource.gallery),
              ),
            ],
          ),
        ),
      ),
    );

    if (source == null) return;

    try {
      if (source == ImageSource.gallery) {
        final List<XFile> pickedList = await picker.pickMultiImage(
          maxWidth: 1600,
          maxHeight: 1600,
          imageQuality: 85,
        );
        final processed = pickedList.isEmpty || !mounted
            ? <XFile>[]
            : await cropAndEnhanceAll(context, pickedList);
        if (processed.isNotEmpty) {
          setState(() {
            _selectedImages.addAll(processed);
            _errors.remove(PharmacyField.image);
          });
        }
      } else {
        final XFile? picked = await picker.pickImage(
          maxWidth: 1600,
          maxHeight: 1600,
          source: ImageSource.camera,
          imageQuality: 85,
        );
        final processed = picked == null || !mounted
            ? null
            : await cropAndEnhance(context, picked);
        if (processed != null) {
          setState(() {
            _selectedImages.add(processed);
            _errors.remove(PharmacyField.image);
          });
        }
      }
    } catch (e) {
      debugPrint('Error picking images: $e');
    }
  }

  void _reset() {
    setState(() {
      _name.clear();
      _expiry.clear();
      _barcode.clear();
      _description.clear();
      _genericName.clear();
      _selling.clear();
      _offer.clear();
      _stock.clear();
      _lowStock.clear();
      _category = null;
      _form = null;
      _dosage = null;
      _unit = null;
      _pickedCategory = null;
      _pickedForm = null;
      _pickedUnit = null;
      _errors.clear();
      _prescription = false;
      _existingImages.clear();
      _selectedImages.clear();
    });
  }

  DioMediaType _getImageContentType(String path) {
    final ext = path.contains('.') ? path.split('.').last.toLowerCase() : '';
    if (ext == 'png') return DioMediaType('image', 'png');
    if (ext == 'webp') return DioMediaType('image', 'webp');
    if (ext == 'gif') return DioMediaType('image', 'gif');
    if (ext == 'svg') return DioMediaType('image', 'svg+xml');
    return DioMediaType('image', 'jpeg');
  }

  String _sanitizeFilename(String path) {
    String name = path.split(RegExp(r'[/\\]')).last;
    final ext = name.contains('.') ? name.split('.').last.toLowerCase() : '';
    if (!['jpg', 'jpeg', 'png', 'webp', 'gif', 'svg'].contains(ext)) {
      name = '$name.jpg';
    }
    return name;
  }

  Future<void> _save() async {
    if (_isSubmitting) return;
    final isEdit = widget.isEdit;

    final itemId =
        _itemId?.toString() ?? widget.initialData?['item_id']?.toString() ?? '';
    if (isEdit && itemId.isEmpty) {
      Fluttertoast.showToast(msg: S.of(context).pharmacyInvItemIdMissing);
      return;
    }

    final problems = validatePharmacyProduct(
      isEdit: isEdit,
      hasImage: _selectedImages.isNotEmpty,
      hasCategory: _pickedCategory != null,
      name: _name.text,
      expiry: _expiry.text,
      price: _selling.text,
      offer: _offer.text,
      stock: _stock.text,
      lowStock: _lowStock.text,
    );
    if (problems.isNotEmpty) {
      _showErrors(problems.map((f, e) => MapEntry(f, _errorText(e))));
      return;
    }

    final price = _selling.text.trim();
    final offer = _offer.text.trim();
    final stock = _stock.text.trim();
    final lowStock = _lowStock.text.trim();
    final dosageText = _dosage ?? '';
    final dosageDigits = dosageText.replaceAll(RegExp(r'[^0-9]'), '');
    final dosage = dosageDigits.isNotEmpty ? dosageDigits : dosageText;

    setState(() {
      _errors.clear();
      _isSubmitting = true;
    });

    DioException? failure;
    try {
      final token = (await getSavedObject("token"))?.toString() ?? "";
      if (token.isNotEmpty) {
        DioClient().updateToken(token);
      }

      // Category, form, unit and dosage are sent only when picked: a new
      // product stays without them and an edited one keeps what it has.
      final formData = FormData.fromMap({
        if (isEdit) 'item_id': itemId,
        if (_pickedCategory != null) 'category_id': '${_pickedCategory!.id}',
        if (_pickedForm != null) 'form_id': '${_pickedForm!.id}',
        if (_pickedUnit != null) 'unit_id': '${_pickedUnit!.id}',
        if (dosage.isNotEmpty) 'dosage': dosage,
        'name': _name.text.trim(),
        'barcode': _barcode.text.trim(),
        'expiry_date': pharmacyExpiryForApi(_expiry.text) ?? '',
        'description': _description.text.trim(),
        'prescription_required': _prescription ? '1' : '0',
        'price': price,
        'offer_price': offer.isEmpty && !isEdit ? price : offer,
        if (stock.isNotEmpty) 'stock': stock,
        if (lowStock.isNotEmpty) 'low_stock_alert': lowStock,
      });
      for (int i = 0; i < _selectedImages.length; i++) {
        final path = _selectedImages[i].path;
        final fileName = _sanitizeFilename(path);
        formData.files.add(
          MapEntry(
            i == 0 ? 'image' : 'images[]',
            await MultipartFile.fromFile(
              path,
              filename: fileName,
              contentType: _getImageContentType(fileName),
            ),
          ),
        );
      }

      final response = await DioClient().post(
        isEdit
            ? ApiEndPoints.updatePharmacyMenuItem
            : ApiEndPoints.addPharmacyMenuItem,
        body: formData,
        onError: (e) => failure = e,
      );

      final body = response.data;
      if (body is Map && body['status'].toString() == 'true') {
        if (isEdit) {
          await _saveGenericName(_menuId);
        } else {
          final data = body['data'];
          final newItemId = data is Map ? data['pharmacy_menu_item_id'] : null;
          if (_hasGenericFields && newItemId != null) {
            await _saveGenericName(await _menuIdOfItem(newItemId));
          }
        }
        Fluttertoast.showToast(
          msg: isEdit
              ? S.current.itemUpdatedSuccessfully
              : S.current.waterProductAddedSuccessfully,
        );
        if (mounted) {
          Navigator.of(context).pop(true);
        }
      } else {
        Fluttertoast.showToast(
          msg:
              serverMessage(body) ??
              (isEdit
                  ? S.current.failedToUpdateItem
                  : S.current.waterFailedToAddProduct),
        );
      }
    } catch (e) {
      debugPrint("Error saving pharmacy menu item: $e");
      if (!_showServerErrors(failure)) {
        Fluttertoast.showToast(msg: friendlyError(e));
      }
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFFFEBE4), Color(0xFFFFF4F0), Color(0xFFFFFFFF)],
              stops: [0, 0.22, 0.42],
            ),
          ),
          child: Column(
            children: [
              SizedBox(height: MediaQuery.paddingOf(context).top + 8),
              _Header(
                title: widget.isEdit
                    ? S.of(context).pharmacyInvEditProduct
                    : S.of(context).waterAddProduct,
                onBack: () => Navigator.of(context).maybePop(),
              ),
              Expanded(
                child: ListView(
                  // Every section stays built, so a failed save can scroll to
                  // the first field with a problem.
                  scrollCacheExtent: const ScrollCacheExtent.pixels(4000),
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _FieldLabel(
                          S.of(context).waterProductImage,
                          color: const Color(0xFF4B5563),
                        ),
                        if ((_existingImages.length + _selectedImages.length) >
                            0)
                          Text(
                            (_existingImages.length + _selectedImages.length) >
                                    1
                                ? S
                                      .of(context)
                                      .waterImagesSelected(
                                        '${_existingImages.length + _selectedImages.length}',
                                      )
                                : S.of(context).waterOneImageSelected,
                            style: appFont(
                              'Inter',
                              color: PharmacyAddProductScreen.orange,
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    if (_existingImages.isEmpty && _selectedImages.isEmpty)
                      _UploadBox(onTap: _pickImages)
                    else
                      _ImagesPreviewList(
                        existingImages: _existingImages,
                        images: _selectedImages,
                        onAddMore: _pickImages,
                        onRemoveExisting: (idx) {
                          setState(() => _existingImages.removeAt(idx));
                        },
                        onRemoveSelected: (idx) {
                          setState(() => _selectedImages.removeAt(idx));
                        },
                      ),
                    _FieldError(
                      _errors[PharmacyField.image],
                      key: _fieldKeys[PharmacyField.image],
                    ),
                    const SizedBox(height: 14),
                    _SectionCard(
                      icon: Icons.info_outline,
                      title: S.of(context).waterBasicInformation,
                      child: Column(
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: _Labeled(
                                  key: _fieldKeys[PharmacyField.category],
                                  label: S.of(context).category,
                                  error: _errors[PharmacyField.category],
                                  child: _SelectCategoryField(
                                    value: _shownLabel(
                                      _pickedCategory,
                                      _category,
                                    ),
                                    items: [
                                      for (final o in _categories)
                                        (o, _optionLabel(o)),
                                    ],
                                    loading: _loadingOptions,
                                    onEmptyTap: _loadOptions,
                                    onChanged: (PharmacyOption o) => setState(
                                      () {
                                        _pickedCategory = o;
                                        _errors.remove(PharmacyField.category);
                                      },
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: _Labeled(
                                  key: _fieldKeys[PharmacyField.form],
                                  label: S.of(context).pharmacyInvForm,
                                  error: _errors[PharmacyField.form],
                                  child: _SelectCategoryField(
                                    value: _shownLabel(_pickedForm, _form),
                                    items: [
                                      for (final o in _attributesOf('form'))
                                        (o, _optionLabel(o)),
                                    ],
                                    loading: _loadingOptions,
                                    onEmptyTap: _loadOptions,
                                    onChanged: (PharmacyOption o) =>
                                        setState(() {
                                          _pickedForm = o;
                                          _errors.remove(PharmacyField.form);
                                        }),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          _Labeled(
                            key: _fieldKeys[PharmacyField.name],
                            error: _errors[PharmacyField.name],
                            label: widget.isEdit
                                ? S.of(context).pharmacyInvMedicineName
                                : S.of(context).waterProductNameEnglish,
                            child: _InputField(
                              onChanged: (_) => _clearError(PharmacyField.name),
                              controller: _name,
                              hint: S.of(context).pharmacyInvMedicineNameHint,
                            ),
                          ),
                          const SizedBox(height: 12),
                          _Labeled(
                            label: S.of(context).pharmacyGenericName,
                            child: _InputField(
                              controller: _genericName,
                              hint: S.of(context).pharmacyGenericNameHint,
                            ),
                          ),
                          const SizedBox(height: 12),
                          _Labeled(
                            label: S.of(context).pharmacyGenericEquivalent,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(10),
                              onTap: () async {
                                final picked =
                                    await GenericEquivalentSheet.show(
                                      context,
                                      excludeMenuId: _menuId,
                                      hasLink: _generic != null,
                                    );
                                if (picked == null || !mounted) return;
                                setState(
                                  () =>
                                      _generic = picked.isEmpty ? null : picked,
                                );
                              },
                              child: InputDecorator(
                                decoration: _fieldDecoration(
                                  hint: S.of(context).pharmacyGenericNone,
                                  suffixIcon: const Icon(
                                    Icons.search,
                                    size: 20,
                                  ),
                                ),
                                isEmpty: _generic == null,
                                child: _generic == null
                                    ? null
                                    : Text(
                                        genericProductName(_generic!),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: appFont(
                                          'Inter',
                                          color: const Color(0xFF1F2937),
                                          fontWeight: FontWeight.w500,
                                          fontSize: 14,
                                        ),
                                      ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: _Labeled(
                                  key: _fieldKeys[PharmacyField.dosage],
                                  error: _errors[PharmacyField.dosage],
                                  label: S.of(context).pharmacyInvDosage,
                                  child: _SelectCategoryField(
                                    value: _dosage,
                                    items: [
                                      for (final d in [
                                        if (_dosage != null &&
                                            _dosage!.isNotEmpty &&
                                            !const [
                                              '250mg',
                                              '500mg',
                                              '1000mg',
                                            ].contains(_dosage))
                                          _dosage!,
                                        '250mg',
                                        '500mg',
                                        '1000mg',
                                      ])
                                        (d, d),
                                    ],
                                    onChanged: (String value) => setState(() {
                                      _dosage = value;
                                      _errors.remove(PharmacyField.dosage);
                                    }),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: _Labeled(
                                  key: _fieldKeys[PharmacyField.unit],
                                  label: S.of(context).quoteUnit,
                                  error: _errors[PharmacyField.unit],
                                  child: _SelectCategoryField(
                                    value: _shownLabel(_pickedUnit, _unit),
                                    items: [
                                      for (final o in _attributesOf('unit'))
                                        (o, _optionLabel(o)),
                                    ],
                                    loading: _loadingOptions,
                                    onEmptyTap: _loadOptions,
                                    onChanged: (PharmacyOption o) =>
                                        setState(() {
                                          _pickedUnit = o;
                                          _errors.remove(PharmacyField.unit);
                                        }),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          _Labeled(
                            key: _fieldKeys[PharmacyField.expiry],
                            error: _errors[PharmacyField.expiry],
                            label: S.of(context).pharmacyInvExpiryDate,
                            child: _InputField(
                              onChanged: (_) =>
                                  _clearError(PharmacyField.expiry),
                              controller: _expiry,
                              hint: 'mm/dd/yyyy',
                            ),
                          ),
                          const SizedBox(height: 12),
                          _Labeled(
                            key: _fieldKeys[PharmacyField.barcode],
                            error: _errors[PharmacyField.barcode],
                            label: S.of(context).waterBarcode,
                            child: _InputField(
                              onChanged: (_) =>
                                  _clearError(PharmacyField.barcode),
                              controller: _barcode,
                              hint: S.of(context).waterScanOrEnterBarcode,
                              trailing: _BarcodeMark(onTap: _scanBarcode),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (!widget.isEdit) ...[
                      const SizedBox(height: 12),
                      _PrescriptionCard(
                        value: _prescription,
                        onChanged: (value) =>
                            setState(() => _prescription = value),
                      ),
                    ],
                    const SizedBox(height: 14),
                    _DescriptionCard(controller: _description),
                    const SizedBox(height: 14),
                    _SectionCard(
                      image: 'lib/pharmacy/Assets/images/currency.png',
                      title: S.of(context).waterPricingMru,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: _Labeled(
                              key: _fieldKeys[PharmacyField.price],
                              error: _errors[PharmacyField.price],
                              label: widget.isEdit
                                  ? S.of(context).price
                                  : S.of(context).waterSellingPrice,
                              child: _PriceField(
                                onChanged: (_) =>
                                    _clearError(PharmacyField.price),
                                controller: _selling,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _Labeled(
                              key: _fieldKeys[PharmacyField.offer],
                              error: _errors[PharmacyField.offer],
                              label: widget.isEdit
                                  ? S.of(context).discountPrice
                                  : S.of(context).waterOfferPrice,
                              child: _PriceField(
                                onChanged: (_) =>
                                    _clearError(PharmacyField.offer),
                                controller: _offer,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    _SectionCard(
                      leading: const _InventoryIcon(),
                      background: const Color(0xFFFFF8F6),
                      titleColor: const Color(0xFF3F4753),
                      title: S.of(context).waterInventoryControl,
                      child: widget.isEdit
                          ? _Labeled(
                              key: _fieldKeys[PharmacyField.stock],
                              error: _errors[PharmacyField.stock],
                              label: S.of(context).waterAvailableStock,
                              child: _InputField(
                                onChanged: (_) =>
                                    _clearError(PharmacyField.stock),
                                controller: _stock,
                                suffix: _unitLabel,
                                suffixColor: const Color(0xFF1F2937),
                                keyboard: TextInputType.number,
                              ),
                            )
                          : Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: _Labeled(
                                    key: _fieldKeys[PharmacyField.stock],
                                    error: _errors[PharmacyField.stock],
                                    label: S.of(context).waterAvailableStock,
                                    child: _InputField(
                                      onChanged: (_) =>
                                          _clearError(PharmacyField.stock),
                                      controller: _stock,
                                      suffix: _unitLabel,
                                      suffixColor: const Color(0xFF1F2937),
                                      keyboard: TextInputType.number,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: _Labeled(
                                    key: _fieldKeys[PharmacyField.lowStock],
                                    error: _errors[PharmacyField.lowStock],
                                    label: S.of(context).waterLowStockAlert,
                                    child: _InputField(
                                      onChanged: (_) =>
                                          _clearError(PharmacyField.lowStock),
                                      controller: _lowStock,
                                      keyboard: TextInputType.number,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ],
                ),
              ),
              _BottomActions(
                isEdit: widget.isEdit,
                onReset: _reset,
                onSave: _isSubmitting ? null : _save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BottomActions extends StatelessWidget {
  const _BottomActions({
    required this.onReset,
    this.onSave,
    this.isEdit = false,
  });

  final VoidCallback onReset;
  final VoidCallback? onSave;
  final bool isEdit;

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Container(
      padding: EdgeInsets.fromLTRB(16, 14, 16, bottom + 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1A1A1A).withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: SizedBox(
              height: 48,
              child: ElevatedButton(
                onPressed: isEdit
                    ? () => Navigator.of(context).maybePop()
                    : onReset,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFF1F5F9),
                  foregroundColor: const Color(0xFF334155),
                  elevation: 0,
                  shadowColor: Colors.transparent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: Text(
                  isEdit ? S.of(context).cancel : S.of(context).reset,
                  style: appFont(
                    'Inter',
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: SizedBox(
              height: 48,
              child: ElevatedButton(
                onPressed: onSave ?? () {},
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFF5317),
                  foregroundColor: Colors.white,
                  elevation: 4,
                  shadowColor: const Color(0xFFFF5317).withValues(alpha: 0.35),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: Text(
                  isEdit
                      ? S.of(context).update
                      : S.of(context).waterSaveProduct,
                  style: appFont(
                    'Inter',
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.onBack, this.title = 'Add Product'});

  final VoidCallback onBack;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: SizedBox(
        height: 44,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Text(
              title,
              style: appFont(
                'Inter',
                color: const Color(0xFF1C1D1B),
                fontWeight: FontWeight.w700,
                fontSize: 18,
                height: 1.2,
              ),
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: InkWell(
                onTap: onBack,
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFFFE0D0)),
                  ),
                  child: const Icon(
                    Icons.chevron_left_rounded,
                    color: PharmacyAddProductScreen.orange,
                    size: 26,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _UploadBox extends StatelessWidget {
  const _UploadBox({this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: CustomPaint(
          painter: const _DashedPainter(),
          child: SizedBox(
            width: double.infinity,
            height: 156,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const _UploadIcon(),
                const SizedBox(height: 12),
                Text(
                  S.of(context).waterTapToUploadImage,
                  style: appFont(
                    'Inter',
                    color: const Color(0xFF394452),
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  S.of(context).waterImageFormatHint,
                  style: appFont(
                    'Inter',
                    color: const Color(0xFF8A8B98),
                    fontWeight: FontWeight.w400,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ImagesPreviewList extends StatelessWidget {
  const _ImagesPreviewList({
    this.existingImages = const [],
    required this.images,
    required this.onAddMore,
    required this.onRemoveSelected,
    required this.onRemoveExisting,
  });

  final List<String> existingImages;
  final List<XFile> images;
  final VoidCallback onAddMore;
  final ValueChanged<int> onRemoveSelected;
  final ValueChanged<int> onRemoveExisting;

  @override
  Widget build(BuildContext context) {
    final totalCount = existingImages.length + images.length;
    return SizedBox(
      height: 110,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: totalCount + 1,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          if (index == totalCount) {
            return Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: onAddMore,
                borderRadius: BorderRadius.circular(14),
                child: CustomPaint(
                  painter: const _DashedPainter(radius: 14),
                  child: Container(
                    width: 95,
                    height: 110,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF8F6),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: const BoxDecoration(
                            color: Color(0xFFD7E9F8),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.add_a_photo_outlined,
                            color: PharmacyAddProductScreen.orange,
                            size: 18,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          S.of(context).waterAddMore,
                          style: appFont(
                            'Inter',
                            color: const Color(0xFF394452),
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }

          final isExisting = index < existingImages.length;
          final Widget imageWidget;
          if (isExisting) {
            final netPath = existingImages[index];
            if (netPath.startsWith('lib/') || netPath.startsWith('assets/')) {
              imageWidget = Image.asset(
                netPath,
                width: 95,
                height: 110,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => const Center(
                  child: Icon(
                    Icons.medication_rounded,
                    color: PharmacyAddProductScreen.orange,
                    size: 28,
                  ),
                ),
              );
            } else {
              imageWidget = AppNetworkImage(
                _resolveImageUrl(netPath),
                width: 95,
                height: 110,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => const Center(
                  child: Icon(
                    Icons.medication_rounded,
                    color: PharmacyAddProductScreen.orange,
                    size: 28,
                  ),
                ),
              );
            }
          } else {
            final fileIndex = index - existingImages.length;
            final img = images[fileIndex];
            imageWidget = Image.file(
              File(img.path),
              width: 95,
              height: 110,
              fit: BoxFit.contain,
            );
          }

          return Stack(
            children: [
              Container(
                width: 95,
                height: 110,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFE5E7EB)),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: imageWidget,
                ),
              ),
              Positioned(
                top: 4,
                right: 4,
                child: GestureDetector(
                  onTap: () {
                    if (isExisting) {
                      onRemoveExisting(index);
                    } else {
                      onRemoveSelected(index - existingImages.length);
                    }
                  },
                  behavior: HitTestBehavior.opaque,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Colors.black54,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.close,
                      size: 14,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

String _resolveImageUrl(String path) {
  final str = path.trim();
  if (str.startsWith('http://') || str.startsWith('https://')) {
    return str;
  }
  if (str.startsWith('//')) {
    return 'https:$str';
  }
  final base = ApiConfigs.IMAGE_URL.trim();
  final uri = Uri.tryParse(base);
  final origin = (uri != null && uri.hasScheme)
      ? '${uri.scheme}://${uri.host}'
      : ''; // only the configured server, never a hard-coded host
  if (str.startsWith('/storage/')) {
    return '$origin$str';
  }
  if (str.startsWith('storage/')) {
    return '$origin/$str';
  }
  if (str.startsWith('/')) {
    final cleanBase = base.endsWith('/')
        ? base.substring(0, base.length - 1)
        : base;
    return '$cleanBase$str';
  }
  final cleanBase = base.endsWith('/') ? base : '$base/';
  return '$cleanBase$str';
}

class _UploadIcon extends StatelessWidget {
  const _UploadIcon();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 52,
      height: 52,
      decoration: const BoxDecoration(
        color: Color(0xFFD7E9F8),
        shape: BoxShape.circle,
      ),
      child: const Icon(
        Icons.add_a_photo_outlined,
        color: PharmacyAddProductScreen.orange,
        size: 26,
      ),
    );
  }
}

class _DashedPainter extends CustomPainter {
  const _DashedPainter({this.radius = 18});

  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFF3C8BA)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(1, 1, size.width - 2, size.height - 2),
          Radius.circular(radius),
        ),
      );
    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final end = (distance + 6).clamp(0, metric.length).toDouble();
        canvas.drawPath(metric.extractPath(distance, end), paint);
        distance += 10;
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    this.icon,
    this.image,
    this.leading,
    this.background = Colors.white,
    this.titleColor = const Color(0xFF3F4753),
    required this.title,
    required this.child,
  });

  final IconData? icon;
  final String? image;
  final Widget? leading;
  final Color background;
  final Color titleColor;
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 16),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1A1A1A).withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (leading != null)
                leading!
              else if (image != null)
                Image.asset(image!, width: 18, height: 18, fit: BoxFit.contain)
              else
                Icon(icon, color: PharmacyAddProductScreen.orange, size: 18),
              const SizedBox(width: 6),
              Text(
                title,
                style: appFont(
                  'Inter',
                  color: titleColor,
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                  letterSpacing: 0.3,
                  height: 1.2,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

class _PrescriptionCard extends StatelessWidget {
  const _PrescriptionCard({required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 14, 10, 14),
      decoration: BoxDecoration(
        color: const Color(0xFFFBF6EC),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  S.of(context).pharmacyInvPrescriptionRequired,
                  style: appFont(
                    'Inter',
                    color: const Color(0xFF1C1D1B),
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  S.of(context).pharmacyInvPrescriptionRequiredHint,
                  style: appFont(
                    'Inter',
                    color: const Color(0xFF53524F),
                    fontWeight: FontWeight.w400,
                    fontSize: 12,
                    height: 1.2,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            thumbColor: const WidgetStatePropertyAll(Colors.white),
            trackColor: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.selected)) {
                return PharmacyAddProductScreen.orange;
              }
              return const Color(0xFFE3E2DF);
            }),
            trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
          ),
        ],
      ),
    );
  }
}

class _Labeled extends StatelessWidget {
  const _Labeled({
    super.key,
    required this.label,
    required this.child,
    this.error,
  });

  final String label;
  final String? error;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _FieldLabel(label),
        const SizedBox(height: 6),
        child,
        _FieldError(error),
      ],
    );
  }
}

/// The problem with one field, in red under it; nothing when there is none.
class _FieldError extends StatelessWidget {
  const _FieldError(this.text, {super.key});

  final String? text;

  @override
  Widget build(BuildContext context) {
    final text = this.text;
    if (text == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Text(
        text,
        style: appFont(
          'Inter',
          color: const Color(0xFFDC2626),
          fontWeight: FontWeight.w500,
          fontSize: 12,
          height: 1.3,
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text, {this.color = const Color(0xFF6B7280)});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: appFont(
        'Inter',
        color: color,
        fontWeight: FontWeight.w500,
        fontSize: 13,
        height: 1.2,
      ),
    );
  }
}

class _SelectCategoryField<T> extends StatelessWidget {
  const _SelectCategoryField({
    required this.value,
    required this.items,
    required this.onChanged,
    this.loading = false,
    this.onEmptyTap,
  });

  /// The label of the current choice.
  final String? value;
  final List<(T, String)> items;
  final ValueChanged<T> onChanged;

  /// The list is on its way / tapped while it is empty (load it again).
  final bool loading;
  final VoidCallback? onEmptyTap;

  static const _border = OutlineInputBorder(
    borderRadius: BorderRadius.all(Radius.circular(12)),
    borderSide: BorderSide(color: Color(0xFFD2D8E1)),
  );

  @override
  Widget build(BuildContext context) {
    final field = _field(context);
    if (items.isEmpty) {
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: loading ? null : onEmptyTap,
        child: field,
      );
    }
    return PopupMenuButton<T>(
      padding: EdgeInsets.zero,
      offset: const Offset(0, 46),
      color: Colors.white,
      onSelected: onChanged,
      itemBuilder: (context) => [
        for (final item in items)
          PopupMenuItem<T>(
            value: item.$1,
            height: 40,
            child: Text(
              item.$2,
              style: appFont(
                'Inter',
                color: const Color(0xFF1F2937),
                fontWeight: FontWeight.w500,
                fontSize: 14,
              ),
            ),
          ),
      ],
      child: field,
    );
  }

  Widget _field(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: InputDecorator(
        decoration: const InputDecoration(
          filled: true,
          fillColor: Color(0xFFF2F4F6),
          isDense: true,
          contentPadding: EdgeInsets.fromLTRB(14, 13, 8, 13),
          suffixIcon: Icon(
            Icons.keyboard_arrow_down_rounded,
            size: 18,
            color: Color(0xFF7C828F),
          ),
          suffixIconConstraints: BoxConstraints(minWidth: 28, minHeight: 18),
          border: _border,
          enabledBorder: _border,
          focusedBorder: _border,
        ),
        child: Text(
          value ?? S.of(context).selectCategory,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: appFont(
            'Inter',
            color: value == null
                ? const Color(0xFF7C828F)
                : const Color(0xFF1F2937),
            fontWeight: FontWeight.w500,
            fontSize: 14,
            height: 1.2,
          ),
        ),
      ),
    );
  }
}

InputDecoration _fieldDecoration({
  String? hint,
  String? suffix,
  Color? suffixColor,
  Widget? suffixIcon,
}) {
  const border = OutlineInputBorder(
    borderRadius: BorderRadius.all(Radius.circular(12)),
    borderSide: BorderSide(color: Color(0xFFD2D8E1)),
  );
  return InputDecoration(
    filled: true,
    fillColor: const Color(0xFFF2F4F6),
    hintText: hint,
    hintStyle: appFont(
      'Inter',
      color: const Color(0xFF7C828F),
      fontWeight: FontWeight.w500,
      fontSize: 14,
    ),
    suffixText: suffix,
    suffixStyle: appFont(
      'Inter',
      color: suffixColor ?? const Color(0xFF9CA3AF),
      fontWeight: FontWeight.w500,
      fontSize: 13,
    ),
    suffixIcon: suffixIcon,
    suffixIconConstraints: const BoxConstraints(minWidth: 48, minHeight: 24),
    isDense: true,
    contentPadding: const EdgeInsets.fromLTRB(14, 13, 12, 13),
    border: border,
    enabledBorder: border,
    focusedBorder: border,
    disabledBorder: border,
  );
}

class _DescriptionCard extends StatelessWidget {
  const _DescriptionCard({required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1A1A1A).withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            S.of(context).waterProductDescription,
            style: appFont(
              'Inter',
              color: const Color(0xFF636973),
              fontWeight: FontWeight.w600,
              fontSize: 15,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            height: 112,
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
            decoration: BoxDecoration(
              color: const Color(0xFFF2F4F6),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFC5CDD9)),
            ),
            child: TextField(
              controller: controller,
              maxLines: null,
              expands: true,
              textAlignVertical: TextAlignVertical.top,
              style: appFont(
                'Inter',
                color: const Color(0xFF1F2937),
                fontWeight: FontWeight.w500,
                fontSize: 14,
                height: 1.3,
              ),
              decoration: InputDecoration(
                isCollapsed: true,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                hintText: S.of(context).cleaningEnterDescription,
                hintStyle: appFont(
                  'Inter',
                  color: const Color(0xFF7C828F),
                  fontWeight: FontWeight.w500,
                  fontSize: 14,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PriceField extends StatelessWidget {
  const _PriceField({required this.controller, this.onChanged});

  final ValueChanged<String>? onChanged;
  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: const Color(0xFFF2F4F6),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              style: appFont(
                'Inter',
                color: const Color(0xFF3F4753),
                fontWeight: FontWeight.w700,
                fontSize: 15,
                height: 1.2,
              ),
              decoration: const InputDecoration(
                isDense: true,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: EdgeInsets.zero,
                isCollapsed: true,
              ),
            ),
          ),
          Text(
            'MRU',
            style: appFont(
              'Inter',
              color: const Color(0xFF6B7280),
              fontWeight: FontWeight.w500,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}

class _InputField extends StatelessWidget {
  const _InputField({
    required this.controller,
    this.hint,
    this.suffix,
    this.suffixColor,
    this.trailing,
    this.keyboard,
    this.onChanged,
  });

  final ValueChanged<String>? onChanged;

  final TextEditingController controller;
  final String? hint;
  final String? suffix;
  final Color? suffixColor;
  final Widget? trailing;
  final TextInputType? keyboard;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      maxLines: 1,
      keyboardType: keyboard,
      style: appFont(
        'Inter',
        color: const Color(0xFF1F2937),
        fontWeight: FontWeight.w500,
        fontSize: 14,
        height: 1.3,
      ),
      decoration: _fieldDecoration(
        hint: hint,
        suffix: suffix,
        suffixColor: suffixColor,
        suffixIcon: trailing,
      ),
    );
  }
}

class _BarcodeMark extends StatelessWidget {
  const _BarcodeMark({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 14),
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: const Image(
          image: AssetImage('lib/pharmacy/Assets/images/barcode.png'),
          width: 22,
          height: 22,
          fit: BoxFit.contain,
        ),
      ),
    );
  }
}

class _InventoryIcon extends StatelessWidget {
  const _InventoryIcon();

  @override
  Widget build(BuildContext context) {
    return const CustomPaint(
      size: Size(18, 18),
      painter: _InventoryIconPainter(),
    );
  }
}

class _InventoryIconPainter extends CustomPainter {
  const _InventoryIconPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = PharmacyAddProductScreen.orange
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3
      ..strokeJoin = StrokeJoin.round;
    final lid = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        size.width * 0.06,
        size.height * 0.04,
        size.width * 0.88,
        size.height * 0.30,
      ),
      const Radius.circular(1.2),
    );
    final body = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        size.width * 0.12,
        size.height * 0.40,
        size.width * 0.76,
        size.height * 0.54,
      ),
      const Radius.circular(1.2),
    );
    canvas.drawRRect(lid, paint);
    canvas.drawRRect(body, paint);
    canvas.drawLine(
      Offset(size.width * 0.36, size.height * 0.64),
      Offset(size.width * 0.58, size.height * 0.64),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
