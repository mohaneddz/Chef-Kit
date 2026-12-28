import 'package:camera/camera.dart';
import 'package:chefkit/blocs/fridge_scanner/fridge_scanner_cubit.dart';
import 'package:chefkit/blocs/fridge_scanner/fridge_scanner_state.dart';
import 'package:chefkit/blocs/inventory/inventory_bloc.dart';
import 'package:chefkit/common/constants.dart';
import 'package:chefkit/domain/fridge_scanner/chosen_fridge_vision_service.dart';
import 'package:chefkit/domain/fridge_scanner/fridge_scanner_config.dart';
import 'package:chefkit/domain/fridge_scanner/fridge_vision_service.dart';
import 'package:chefkit/l10n/app_localizations.dart';
import 'package:chefkit/views/widgets/cook_sheet.dart';
import 'package:chefkit/views/widgets/inventory/fridge_camera_view.dart';
import 'package:chefkit/views/widgets/inventory/fridge_scan_review.dart';
import 'package:chefkit/views/widgets/inventory/fridge_spatial_overlay.dart';
import 'package:chefkit/views/widgets/state_message.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

enum _Camera { starting, ready, denied, blocked, unavailable }

/// Photo of the fridge, labels on the photo, then a list to confirm.
class FridgeScannerPage extends StatefulWidget {
  final FridgeVisionService? vision;

  const FridgeScannerPage({super.key, this.vision});

  @override
  State<FridgeScannerPage> createState() => _FridgeScannerPageState();
}

class _FridgeScannerPageState extends State<FridgeScannerPage>
    with WidgetsBindingObserver {
  late final _scanner = FridgeScannerCubit(
    inventory: context.read<InventoryBloc>(),
    vision: widget.vision ?? ChosenFridgeVisionService(),
  );
  CameraController? _controller;
  _Camera _camera = _Camera.starting;
  bool _isStarting = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _startCamera();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller?.dispose();
    _scanner.close();
    super.dispose();
  }

  // The system takes the camera away in the background, so it is released on
  // the way out and started again only if the user is still about to shoot.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive) {
      _stopCamera();
    } else if (state == AppLifecycleState.resumed &&
        _scanner.state.status == FridgeScannerStatus.capture) {
      _startCamera(ask: false);
    }
  }

  void _stopCamera() {
    final controller = _controller;
    if (controller == null) return;
    setState(() {
      _controller = null;
      _camera = _Camera.starting;
    });
    controller.dispose();
  }

  Future<void> _startCamera({bool ask = true}) async {
    if (_isStarting || _controller != null) return;
    _isStarting = true;
    CameraController? controller;
    var result = _Camera.unavailable;
    try {
      final hasCameraPlugin =
          !kIsWeb &&
          (defaultTargetPlatform == TargetPlatform.android ||
              defaultTargetPlatform == TargetPlatform.iOS);
      if (hasCameraPlugin) {
        final permission = ask
            ? await Permission.camera.request()
            : await Permission.camera.status;
        if (permission.isGranted) {
          final cameras = await availableCameras();
          if (cameras.isNotEmpty) {
            controller = CameraController(
              cameras.firstWhere(
                (camera) => camera.lensDirection == CameraLensDirection.back,
                orElse: () => cameras.first,
              ),
              ResolutionPreset.high,
              enableAudio: false,
            );
            await controller.initialize();
            result = _Camera.ready;
          }
        } else {
          result = permission.isPermanentlyDenied || permission.isRestricted
              ? _Camera.blocked
              : _Camera.denied;
        }
      }
    } catch (_) {
      controller?.dispose();
      controller = null;
      result = _Camera.unavailable;
    } finally {
      _isStarting = false;
    }
    if (!mounted) {
      controller?.dispose();
      return;
    }
    setState(() {
      _controller = controller;
      _camera = result;
    });
  }

  void _say(String message) => ScaffoldMessenger.of(context)
    ..clearSnackBars()
    ..showSnackBar(SnackBar(content: Text(message)));

  Future<void> _takePhoto() async {
    try {
      final file = await _controller!.takePicture();
      await _scan(await file.readAsBytes());
    } on CameraException {
      if (mounted) _say(AppLocalizations.of(context)!.scannerErrorResponse);
    }
  }

  Future<void> _choosePhoto() async {
    try {
      final file = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 2000,
      );
      if (file != null) await _scan(await file.readAsBytes());
    } on PlatformException {
      if (mounted) _say(AppLocalizations.of(context)!.scannerErrorResponse);
    }
  }

  Future<void> _useSample() async {
    final photo = await rootBundle.load('assets/images/sample_fridge.jpg');
    if (mounted) {
      await _scanner.analyze(photo.buffer.asUint8List(), isSample: true);
    }
  }

  Future<void> _scan(Uint8List photo) async {
    if (!mounted) return;
    // Consent covers sending the photo away, which an on-device scan never does.
    if (!await FridgeScannerConfig.scansOnDevice() && !await _hasConsent()) {
      return;
    }
    if (!mounted) return;
    await _scanner.analyze(photo);
  }

  Future<bool> _hasConsent() async {
    if (await FridgeScannerConfig.hasPhotoConsent()) return true;
    if (!mounted) return false;
    final l10n = AppLocalizations.of(context)!;
    final agreed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(l10n.scannerConsentTitle),
        content: Text(l10n.scannerConsentMessage),
        scrollable: true,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: Text(l10n.cancel),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: Text(l10n.agreeAndScan),
          ),
        ],
      ),
    );
    if (agreed != true) return false;
    await FridgeScannerConfig.rememberPhotoConsent();
    return true;
  }

  Future<void> _chooseModel() async {
    final l10n = AppLocalizations.of(context)!;
    final current = await FridgeScannerConfig.scansOnDevice();
    if (!mounted) return;
    final chosen = await showDialog<bool>(
      context: context,
      builder: (dialog) => SimpleDialog(
        title: Text(l10n.scannerModelTitle),
        children: [
          for (final (onDevice, title, detail) in [
            (false, l10n.scannerModelOnline, l10n.scannerModelOnlineDetail),
            (true, l10n.scannerModelDevice, l10n.scannerModelDeviceDetail),
          ])
            ListTile(
              selected: onDevice == current,
              trailing: onDevice == current ? const Icon(Icons.check) : null,
              title: Text(title),
              subtitle: Text(detail),
              onTap: () => Navigator.pop(dialog, onDevice),
            ),
        ],
      ),
    );
    if (chosen != null) await FridgeScannerConfig.setScansOnDevice(chosen);
  }

  Future<void> _editKey() async {
    final l10n = AppLocalizations.of(context)!;
    var key = await FridgeScannerConfig.loadGeminiApiKey() ?? '';
    if (!mounted) return;
    final isSaved = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(l10n.scannerKeyTitle),
        scrollable: true,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.scannerKeyMessage),
            const SizedBox(height: 16),
            TextFormField(
              initialValue: key,
              onChanged: (value) => key = value,
              obscureText: true,
              autocorrect: false,
              enableSuggestions: false,
              decoration: InputDecoration(labelText: l10n.scannerKeyLabel),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: Text(l10n.cancel),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: Text(l10n.save),
          ),
        ],
      ),
    );
    if (isSaved != true) return;
    await FridgeScannerConfig.saveGeminiApiKey(key);
    final state = _scanner.state;
    if (mounted && state.status == FridgeScannerStatus.error) {
      await _scanner.analyze(state.photo!);
    }
  }

  void _restart() {
    _scanner.restart();
    _startCamera(ask: false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocProvider.value(
      value: _scanner,
      child: BlocBuilder<FridgeScannerCubit, FridgeScannerState>(
        builder: (context, state) => PopScope(
          // Back steps out of a scan before it leaves the scanner.
          canPop:
              state.status == FridgeScannerStatus.capture ||
              state.status == FridgeScannerStatus.confirmed,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) _restart();
          },
          child: Scaffold(
            appBar: AppBar(
              title: Text(l10n.scannerTitle),
              actions: [
                if (state.status != FridgeScannerStatus.confirmed) ...[
                  IconButton(
                    tooltip: l10n.scannerModelTitle,
                    onPressed: _chooseModel,
                    icon: const Icon(Icons.memory_outlined),
                  ),
                  IconButton(
                    tooltip: l10n.scannerKeyTitle,
                    onPressed: _editKey,
                    icon: const Icon(Icons.key_outlined),
                  ),
                ],
              ],
            ),
            body: SafeArea(
              child: switch (state.status) {
                FridgeScannerStatus.capture => _capture(l10n),
                FridgeScannerStatus.analyzing => _analyzing(l10n, state),
                FridgeScannerStatus.reviewing => FridgeScanReview(
                  state: state,
                  onNewPhoto: _restart,
                ),
                FridgeScannerStatus.confirmed => _confirmed(l10n, state),
                FridgeScannerStatus.error => _error(l10n, state.error!),
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _capture(AppLocalizations l10n) {
    final photoActions = {l10n.trySamplePhoto: _useSample};
    return switch (_camera) {
      _Camera.starting => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 16,
          children: [
            const CircularProgressIndicator(),
            Text(l10n.scannerPreparing),
          ],
        ),
      ),
      _Camera.ready => FridgeCameraView(
        controller: _controller!,
        onTakePhoto: _takePhoto,
        onChoosePhoto: _choosePhoto,
        onUseSample: _useSample,
      ),
      _Camera.denied || _Camera.blocked => StateMessage(
        icon: Icons.no_photography_outlined,
        title: l10n.cameraAccessTitle,
        message: l10n.cameraAccessMessage,
        actionLabel: _camera == _Camera.blocked
            ? l10n.openSettings
            : l10n.allowCamera,
        onAction: _camera == _Camera.blocked ? openAppSettings : _startCamera,
        otherActions: {l10n.choosePhoto: _choosePhoto, ...photoActions},
      ),
      _Camera.unavailable => StateMessage(
        icon: Icons.document_scanner_outlined,
        title: l10n.scannerIntroTitle,
        message: l10n.scannerIntroMessage,
        actionLabel: l10n.choosePhoto,
        onAction: _choosePhoto,
        otherActions: photoActions,
      ),
    };
  }

  Widget _analyzing(AppLocalizations l10n, FridgeScannerState state) => Padding(
    padding: const EdgeInsets.all(20),
    child: Column(
      children: [
        Expanded(
          child: FridgeSpatialOverlay(
            photo: state.photo!,
            lang: context.read<InventoryBloc>().state.currentLang,
            isScanning: true,
          ),
        ),
        const SizedBox(height: 20),
        Semantics(
          liveRegion: true,
          child: Text(
            l10n.scannerAnalyzing,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          l10n.scannerAnalyzingHint,
          textAlign: TextAlign.center,
          style: TextStyle(color: context.mutedText),
        ),
        const SizedBox(height: 8),
        TextButton(
          onPressed: _restart,
          style: TextButton.styleFrom(
            foregroundColor: context.brandText,
            minimumSize: const Size(120, 48),
          ),
          child: Text(l10n.cancel),
        ),
      ],
    ),
  );

  Widget _confirmed(AppLocalizations l10n, FridgeScannerState state) =>
      StateMessage(
        icon: Icons.check_circle_outline,
        title: l10n.scannerDoneTitle(state.addedCount),
        message: l10n.scannerDoneMessage,
        actionLabel: l10n.cookTitle,
        onAction: () => showCookSheet(
          context,
          onChooseIngredients: () => Navigator.pop(context),
        ),
        otherActions: {l10n.backToKitchen: () => Navigator.pop(context)},
      );

  Widget _error(AppLocalizations l10n, FridgeVisionErrorCode error) {
    final needsKey =
        error == FridgeVisionErrorCode.apiKeyMissing ||
        error == FridgeVisionErrorCode.unauthorized;
    return StateMessage(
      icon: needsKey ? Icons.key_outlined : Icons.error_outline,
      title: needsKey ? l10n.scannerKeyTitle : l10n.scannerFailedTitle,
      message: switch (error) {
        FridgeVisionErrorCode.apiKeyMissing => l10n.scannerKeyMessage,
        FridgeVisionErrorCode.unauthorized => l10n.scannerKeyRejected,
        FridgeVisionErrorCode.networkError => l10n.scannerErrorNetwork,
        FridgeVisionErrorCode.timeout => l10n.scannerErrorTimeout,
        FridgeVisionErrorCode.rateLimited => l10n.scannerErrorBusy,
        FridgeVisionErrorCode.invalidResponse => l10n.scannerErrorResponse,
      },
      actionLabel: needsKey ? l10n.scannerKeyLabel : l10n.retry,
      onAction: needsKey
          ? _editKey
          : () => _scanner.analyze(_scanner.state.photo!),
      otherActions: {
        l10n.choosePhoto: _choosePhoto,
        l10n.trySamplePhoto: _useSample,
      },
    );
  }
}
