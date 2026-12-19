import 'dart:async';
import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:dio/dio.dart' as dio;
import 'package:flutter/material.dart';
import 'package:flutter_localization/flutter_localization.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart' hide TextDirection;

import '../../utils/utils.dart';
import '../../configs/ApiConfigs.dart';
import '../../configs/Dioclient.dart';
import '../../generated/l10n.dart';
import '../../resources/colors.dart';
import '../home/vendor_order_details.dart';
import 'package:saimpex_vendor/resources/fonts.dart';

// The store's chat with the order's driver (client, 18 Dec). Same screen as
// the delivery app's DriverChat; here the other side is always the driver.
// Backend: GET orderChat, POST orderChat/send (vendorapp/, with=driver).
// Backend: GET orderChat, POST orderChat/send. No Figma frame: built in the
// style of the SAIMPEX support chat (SupportChat.dart).
const Color _pageBg = Color(0xffFDF9F0);
const Color _orderBg = Color(0xffFFF1E6);
const Color _inputBg = Color(0xffF3F4F6);
const Color _text = Color(0xff111827);
const Color _muted = Color(0xff6B7280);

class OrderDriverChat extends StatefulWidget {
  const OrderDriverChat({
    super.key,
    required this.orderId,
    required this.withSide,
    this.orderCode,
  });

  final String orderId;

  /// `vendor` (the store) or `customer`.
  final String withSide;
  final String? orderCode;

  /// The chat on screen, so a push for it refreshes it instead of notifying.
  static String? openKey;
  static void Function()? _refreshOpen;

  static String chatKey(String orderId, String withSide) => '$orderId|$withSide';

  static void open(String orderId, String withSide, {String? orderCode}) {
    if (openKey == chatKey(orderId, withSide)) {
      _refreshOpen?.call();
      return;
    }
    Get.to(
      () => OrderDriverChat(
        orderId: orderId,
        withSide: withSide,
        orderCode: orderCode,
      ),
    );
  }

  /// A push for [orderId]/[withSide] arrived: true when that chat is open
  /// (it reloads, and no notification is needed).
  static bool refreshIfOpen(String orderId, String withSide) {
    if (openKey != chatKey(orderId, withSide)) return false;
    _refreshOpen?.call();
    return true;
  }

  @override
  State<OrderDriverChat> createState() => _OrderDriverChatState();
}

class _OrderDriverChatState extends State<OrderDriverChat> {
  final _input = TextEditingController();
  final _scroll = ScrollController();
  List<Map<String, dynamic>> _messages = [];
  String? _orderCode;
  String? _withName;
  bool _canSend = true;
  bool _loading = true;
  bool _failed = false;
  bool _sending = false;
  Timer? _poll;

  TextStyle _style(double size, FontWeight weight, Color color) =>
      appFont('Rubik', fontSize: size, fontWeight: weight, color: color);

  @override
  void initState() {
    super.initState();
    _orderCode = widget.orderCode;
    OrderDriverChat.openKey = OrderDriverChat.chatKey(widget.orderId, widget.withSide);
    OrderDriverChat._refreshOpen = () => _load(quiet: true);
    _load();
    // No socket for this chat: check for new messages while it is open.
    _poll = Timer.periodic(
      const Duration(seconds: 6),
      (_) => _load(quiet: true),
    );
  }

  @override
  void dispose() {
    _poll?.cancel();
    if (OrderDriverChat.openKey == OrderDriverChat.chatKey(widget.orderId, widget.withSide)) {
      OrderDriverChat.openKey = null;
      OrderDriverChat._refreshOpen = null;
    }
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _load({bool quiet = false}) async {
    if (!quiet) {
      setState(() {
        _loading = true;
        _failed = false;
      });
    }
    try {
      final token = await getSavedObject("token");
      DioClient().updateToken('${token ?? ''}');
      final response = await DioClient().get(
        ApiEndPoints.orderChat,
        query: {"order_id": widget.orderId, "with": widget.withSide},
      );
      final data = response.data is Map ? response.data['data'] : null;
      if (data is Map) {
        final before = _messages.length;
        _messages = (data['messages'] is List ? data['messages'] as List : [])
            .whereType<Map>()
            .map(Map<String, dynamic>.from)
            .toList();
        _orderCode = data['order_code']?.toString() ?? _orderCode;
        _withName = data['with_name']?.toString();
        _canSend = data['can_send'] != false;
        _failed = false;
        if (_messages.length != before) _toBottom();
      }
    } catch (e) {
      debugPrint("driver chat: $e");
      if (!quiet) _failed = true;
    }
    if (mounted) setState(() => _loading = false);
  }

  void _toBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.jumpTo(_scroll.position.maxScrollExtent);
      }
    });
  }

  String _time(dynamic at) {
    final d = DateTime.tryParse(at?.toString() ?? '')?.toLocal();
    return d == null ? '' : DateFormat('HH:mm', 'en').format(d);
  }

  Future<void> _send({File? image}) async {
    final text = _input.text.trim();
    if ((text.isEmpty && image == null) || _sending) return;
    setState(() => _sending = true);
    try {
      final token = await getSavedObject("token");
      DioClient().updateToken('${token ?? ''}');
      final form = dio.FormData.fromMap({
        'order_id': widget.orderId,
        'with': widget.withSide,
        if (text.isNotEmpty && image == null) 'message': text,
        if (image != null)
          'image': await dio.MultipartFile.fromFile(
            image.path,
            filename: 'chat_${DateTime.now().millisecondsSinceEpoch}.jpg',
          ),
      });
      final response = await DioClient().post(
        ApiEndPoints.orderChatSend,
        body: form,
      );
      final ok = response.data is Map && response.data['status'] == true;
      if (ok) {
        if (image == null) _input.clear();
        await _load(quiet: true);
        _toBottom();
      } else if (mounted) {
        showToast(context, S.of(context).chatSendFailed);
      }
    } catch (e) {
      debugPrint("driver chat send: $e");
      if (mounted) showToast(context, S.of(context).chatSendFailed);
    }
    if (mounted) setState(() => _sending = false);
  }

  Future<void> _pickImage() async {
    final s = S.of(context);
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera, color: colorPrimary),
              title: Text(s.camera),
              onTap: () => Navigator.pop(ctx, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library, color: colorPrimary),
              title: Text(s.gallery),
              onTap: () => Navigator.pop(ctx, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
    if (source == null) return;
    final picked = await ImagePicker().pickImage(
      source: source,
      maxWidth: 1600,
      imageQuality: 80,
    );
    if (picked != null) await _send(image: File(picked.path));
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final rtl =
        FlutterLocalization.instance.currentLocale?.languageCode == 'ar';
    final title = _withName?.isNotEmpty == true ? _withName! : s.chatDriver;
    final code = _orderCode ?? widget.orderId;
    return Directionality(
      textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: _pageBg,
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: Row(
                  children: [
                    Material(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      elevation: 1,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(10),
                        onTap: () => Get.back(),
                        child: const SizedBox(
                          width: 36,
                          height: 36,
                          child: Icon(Icons.chevron_left, color: colorPrimary),
                        ),
                      ),
                    ),
                    Expanded(
                      child: Column(
                        children: [
                          Text(
                            title,
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: _style(17, FontWeight.w600, _text),
                          ),
                          Text(
                            s.chatDriver,
                            style: _style(11, FontWeight.w400, _muted),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 36),
                  ],
                ),
              ),
              Container(
                margin: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: _orderBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${s.chatOrder} #$code',
                        style: _style(14, FontWeight.w600, _text),
                      ),
                    ),
                    InkWell(
                      onTap: () =>
                          Get.to(() => VendorOrderDetails(orderId: widget.orderId)),
                      child: Text(
                        s.openOrder,
                        style: _style(13, FontWeight.w600, colorPrimary),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: RefreshIndicator(
                  color: colorPrimary,
                  onRefresh: () => _load(quiet: true),
                  child: _loading && _messages.isEmpty
                      ? const Center(
                          child: CircularProgressIndicator(color: colorPrimary),
                        )
                      : ListView.builder(
                          controller: _scroll,
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          itemCount: _messages.isEmpty ? 1 : _messages.length,
                          itemBuilder: (context, i) => _messages.isEmpty
                              ? Padding(
                                  padding: const EdgeInsets.only(top: 60),
                                  child: Text(
                                    _failed ? s.chatLoadFailed : '',
                                    textAlign: TextAlign.center,
                                    style: _style(14, FontWeight.w400, _muted),
                                  ),
                                )
                              : _bubble(context, _messages[i]),
                        ),
                ),
              ),
              if (!_canSend)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
                  child: Text(
                    s.chatClosed,
                    textAlign: TextAlign.center,
                    style: _style(13, FontWeight.w500, _muted),
                  ),
                )
              else
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 4, 16, 12),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: _sending ? null : _pickImage,
                        icon: const Icon(
                          Icons.add_photo_alternate_outlined,
                          color: colorPrimary,
                        ),
                      ),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsetsDirectional.only(
                            start: 14,
                            end: 6,
                          ),
                          decoration: BoxDecoration(
                            color: _inputBg,
                            borderRadius: BorderRadius.circular(24),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: _input,
                                  minLines: 1,
                                  maxLines: 4,
                                  maxLength: 2000,
                                  textInputAction: TextInputAction.send,
                                  onSubmitted: (_) => _send(),
                                  style: _style(14, FontWeight.w400, _text),
                                  decoration: InputDecoration(
                                    hintText: s.typeAMessage,
                                    hintStyle: _style(
                                      14,
                                      FontWeight.w400,
                                      _muted,
                                    ),
                                    border: InputBorder.none,
                                    counterText: '',
                                  ),
                                ),
                              ),
                              InkWell(
                                onTap: _sending ? null : () => _send(),
                                child: CircleAvatar(
                                  radius: 18,
                                  backgroundColor: colorPrimary,
                                  child: _sending
                                      ? const SizedBox(
                                          width: 16,
                                          height: 16,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: Colors.white,
                                          ),
                                        )
                                      : Icon(
                                          rtl ? Icons.arrow_back : Icons.send,
                                          size: 18,
                                          color: Colors.white,
                                        ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _bubble(BuildContext context, Map<String, dynamic> m) {
    final mine = m['from']?.toString() == 'vendor';
    final time = _time(m['at']);
    final text = m['text']?.toString() ?? '';
    final image = m['image_url']?.toString() ?? '';
    final read = m['read'] == true;
    return Align(
      alignment: mine
          ? AlignmentDirectional.centerEnd
          : AlignmentDirectional.centerStart,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        decoration: BoxDecoration(
          color: mine ? colorPrimary : Colors.white,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (image.isNotEmpty)
              GestureDetector(
                onTap: () => Get.to(() => _FullImage(url: image)),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: CachedNetworkImage(
                    imageUrl: image,
                    width: 200,
                    height: 200,
                    memCacheWidth: 600,
                    fit: BoxFit.cover,
                    placeholder: (_, __) => const SizedBox(
                      width: 200,
                      height: 200,
                      child: Center(
                        child: CircularProgressIndicator(color: colorPrimary),
                      ),
                    ),
                    errorWidget: (_, __, ___) => const SizedBox(
                      width: 200,
                      height: 120,
                      child: Icon(Icons.broken_image_outlined),
                    ),
                  ),
                ),
              ),
            if (text.isNotEmpty) ...[
              if (image.isNotEmpty) const SizedBox(height: 6),
              Text(
                text,
                style: _style(14, FontWeight.w400, mine ? Colors.white : _text),
              ),
            ],
            const SizedBox(height: 4),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  time,
                  style: _style(
                    11,
                    FontWeight.w400,
                    mine ? Colors.white70 : _muted,
                  ),
                ),
                if (mine) ...[
                  const SizedBox(width: 4),
                  Icon(
                    read ? Icons.done_all : Icons.done,
                    size: 14,
                    color: Colors.white70,
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _FullImage extends StatelessWidget {
  const _FullImage({required this.url});
  final String url;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.black,
    appBar: AppBar(
      backgroundColor: Colors.black,
      iconTheme: const IconThemeData(color: Colors.white),
    ),
    body: Center(
      child: InteractiveViewer(child: CachedNetworkImage(imageUrl: url)),
    ),
  );
}
