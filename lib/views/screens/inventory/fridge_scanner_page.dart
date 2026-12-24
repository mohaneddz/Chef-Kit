import 'dart:io' show Platform;

import 'package:camera/camera.dart';
import 'package:chefkit/blocs/fridge_scanner/fridge_scanner_cubit.dart';
import 'package:chefkit/blocs/fridge_scanner/fridge_scanner_state.dart';
import 'package:chefkit/blocs/inventory/inventory_bloc.dart';
import 'package:chefkit/common/constants.dart';
import 'package:chefkit/domain/fridge_scanner/detected_ingredient.dart';
import 'package:chefkit/domain/fridge_scanner/fridge_scanner_config.dart';
import 'package:chefkit/domain/fridge_scanner/fridge_vision_service.dart';
import 'package:chefkit/views/screens/recipe/recipe_loading_page.dart';
import 'package:chefkit/views/widgets/inventory/fridge_spatial_overlay.dart';
import 'package:chefkit/views/widgets/recipe_generation_modal.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:permission_handler/permission_handler.dart';

class FridgeScannerPage extends StatefulWidget {
  /// Optional injected vision service (used in tests or custom deployments).
  final FridgeVisionService? visionService;

  /// When true, skips native camera initialization (useful for widget tests).
  final bool skipCameraInit;

  const FridgeScannerPage({
    super.key,
    this.visionService,
    this.skipCameraInit = false,
  });

  @override
  State<FridgeScannerPage> createState() => _FridgeScannerPageState();
}

class _FridgeScannerPageState extends State<FridgeScannerPage>
    with WidgetsBindingObserver {
  late final FridgeScannerCubit _cubit;
  final ImagePicker _imagePicker = ImagePicker();
  CameraController? _cameraController;
  bool _hasCamera = false;
  bool _isCapturing = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _cubit = FridgeScannerCubit(visionService: widget.visionService);
    if (widget.skipCameraInit) {
      _cubit.setCameraUnavailable();
    } else {
      _initCameraFlow();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _cameraController?.dispose();
    _cubit.close();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final controller = _cameraController;
    if (controller == null || !controller.value.isInitialized) return;
    if (state == AppLifecycleState.inactive) {
      controller.dispose();
      _cameraController = null;
    } else if (state == AppLifecycleState.resumed &&
        _cubit.state.status == FridgeScannerStatus.cameraReady) {
      _initCameraFlow();
    }
  }

  bool get _isMobilePlatform {
    if (kIsWeb) return false;
    return Platform.isAndroid || Platform.isIOS;
  }

  Future<void> _initCameraFlow() async {
    _cubit.setCheckingPermission();

    if (!_isMobilePlatform) {
      _hasCamera = false;
      _cubit.setCameraUnavailable();
      return;
    }

    try {
      final status = await Permission.camera.request();
      if (!mounted) return;
      if (status.isPermanentlyDenied || status.isRestricted) {
        _cubit.setPermissionDenied(permanentlyDenied: true);
        return;
      }
      if (!status.isGranted) {
        _cubit.setPermissionDenied(permanentlyDenied: false);
        return;
      }

      final cameras = await availableCameras();
      if (!mounted) return;
      if (cameras.isEmpty) {
        _hasCamera = false;
        _cubit.setCameraUnavailable();
        return;
      }

      final backCamera = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );

      final controller = CameraController(
        backCamera,
        ResolutionPreset.high,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.jpeg,
      );
      await controller.initialize();
      if (!mounted) {
        await controller.dispose();
        return;
      }
      _cameraController = controller;
      _hasCamera = true;
      _cubit.setCameraReady();
    } catch (_) {
      if (!mounted) return;
      _hasCamera = false;
      _cubit.setCameraUnavailable();
    }
  }

  List<Map<String, String>> _getFullCatalog() {
    final inv = context.read<InventoryBloc>().state;
    return [...inv.available, ...inv.browse];
  }

  Set<String> _getExistingKeys() {
    final inv = context.read<InventoryBloc>().state;
    return inv.available.map((e) => e['key'] ?? '').where((k) => k.isNotEmpty).toSet();
  }

  Future<void> _captureFromCamera() async {
    final controller = _cameraController;
    if (controller == null || !controller.value.isInitialized || _isCapturing) {
      return;
    }
    setState(() => _isCapturing = true);
    try {
      final file = await controller.takePicture();
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      await _cubit.analyzeImage(
        imageBytes: bytes,
        catalog: _getFullCatalog(),
        existingInventoryKeys: _getExistingKeys(),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not capture photo. Try gallery import.')),
      );
    } finally {
      if (mounted) setState(() => _isCapturing = false);
    }
  }

  Future<void> _pickFromGallery() async {
    try {
      final file = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1600,
        imageQuality: 88,
      );
      if (file == null || !mounted) return;
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      await _cubit.analyzeImage(
        imageBytes: bytes,
        catalog: _getFullCatalog(),
        existingInventoryKeys: _getExistingKeys(),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not load photo from gallery.')),
      );
    }
  }

  Future<void> _runSampleFridgeDemo() async {
    try {
      final data = await rootBundle.load('assets/images/sample_fridge.jpg');
      if (!mounted) return;
      await _cubit.analyzeImage(
        imageBytes: data.buffer.asUint8List(),
        catalog: _getFullCatalog(),
        existingInventoryKeys: _getExistingKeys(),
        isSampleDemo: true,
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Sample fridge asset unavailable.')),
      );
    }
  }

  Future<void> _openApiKeySettings() async {
    final existing = await FridgeScannerConfig.loadGeminiApiKey() ?? '';
    if (!mounted) return;
    final controller = TextEditingController(text: existing);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Scanner AI Engine Settings',
          style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w700),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'ChefKit uses Gemini 2.5 Flash for 2D bounding-box fridge scanning. Paste a free Google AI Studio API key below to scan your own fridge photos.',
              style: TextStyle(
                fontSize: 13,
                color: isDark ? AppColors.darkTextSecondary : AppColors.textGray,
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: controller,
              obscureText: true,
              decoration: InputDecoration(
                hintText: 'AIza...',
                prefixIcon: const Icon(LucideIcons.key, size: 18),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              await FridgeScannerConfig.saveGeminiApiKey(controller.text);
              if (dialogCtx.mounted) Navigator.pop(dialogCtx, true);
            },
            child: const Text('Save Key'),
          ),
        ],
      ),
    );

    if (saved == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gemini API key updated. Ready to scan!'),
        ),
      );
      if (_cubit.state.status == FridgeScannerStatus.error &&
          _cubit.state.capturedImageBytes != null) {
        await _cubit.analyzeImage(
          imageBytes: _cubit.state.capturedImageBytes!,
          catalog: _getFullCatalog(),
          existingInventoryKeys: _getExistingKeys(),
        );
      }
    }
  }

  Future<void> _openCatalogPicker({String? remapDetectionId}) async {
    final catalog = _getFullCatalog();
    final lang = context.read<InventoryBloc>().state.currentLang;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final chosen = await showModalBottomSheet<Map<String, String>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? AppColors.darkCard : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) {
        String query = '';
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            final filtered = catalog.where((item) {
              if (query.isEmpty) return true;
              final q = query.toLowerCase();
              return (item['name_$lang'] ?? '').toLowerCase().contains(q) ||
                  (item['name_en'] ?? '').toLowerCase().contains(q);
            }).toList();

            return DraggableScrollableSheet(
              expand: false,
              initialChildSize: 0.72,
              maxChildSize: 0.9,
              minChildSize: 0.45,
              builder: (_, scrollController) => Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.grey[400],
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      remapDetectionId != null
                          ? 'Correct Ingredient'
                          : 'Add Missing Ingredient',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      autofocus: true,
                      onChanged: (v) => setSheetState(() => query = v),
                      decoration: InputDecoration(
                        hintText: 'Search ChefKit ingredients...',
                        prefixIcon: const Icon(LucideIcons.search, size: 18),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Expanded(
                      child: ListView.separated(
                        controller: scrollController,
                        itemCount: filtered.length,
                        separatorBuilder: (_, __) => const Divider(height: 1),
                        itemBuilder: (_, index) {
                          final item = filtered[index];
                          final name =
                              item['name_$lang'] ?? item['name_en'] ?? '';
                          final type =
                              item['type_$lang'] ?? item['type_en'] ?? '';
                          return ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              vertical: 4,
                              horizontal: 4,
                            ),
                            leading: _ingredientThumb(item['imageUrl']),
                            title: Text(
                              name,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontFamily: 'Poppins',
                              ),
                            ),
                            subtitle: Text(type),
                            trailing: const Icon(
                              Icons.add_circle_outline,
                              color: AppColors.red600,
                            ),
                            onTap: () => Navigator.pop(sheetCtx, item),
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

    if (chosen == null || !mounted) return;
    if (remapDetectionId != null) {
      _cubit.remapDetection(
        id: remapDetectionId,
        newCatalogItem: chosen,
        existingInventoryKeys: _getExistingKeys(),
      );
    } else {
      _cubit.addManualDetection(
        catalogItem: chosen,
        existingInventoryKeys: _getExistingKeys(),
      );
    }
  }

  void _openRecipeDiscovery() {
    final invState = context.read<InventoryBloc>().state;
    final lang = invState.currentLang;
    final availableItems = invState.available;

    final displayIngredients = availableItems
        .map((e) => e['name_$lang'] ?? e['name_en'] ?? '')
        .where((name) => name.isNotEmpty)
        .toList();
    final backendIngredients = availableItems
        .map((e) => e['key'] ?? e['name_en'] ?? '')
        .where((name) => name.isNotEmpty)
        .toList();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => RecipeGenerationModal(
        availableIngredients: displayIngredients,
        backendIngredients: backendIngredients,
        onProceed: (duration, selectedDisplayIngredients) {
          final selectedBackend = <String>[];
          for (int i = 0; i < displayIngredients.length; i++) {
            if (selectedDisplayIngredients.contains(displayIngredients[i])) {
              selectedBackend.add(backendIngredients[i]);
            }
          }
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (ctx) => RecipeLoadingPage(
                selectedIngredients: selectedBackend,
                displayIngredients: selectedDisplayIngredients,
                duration: duration,
                language: Localizations.localeOf(ctx).languageCode,
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _ingredientThumb(String? assetPath) {
    if (assetPath == null || assetPath.isEmpty) {
      return Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: AppColors.red600.withOpacity(0.12),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(LucideIcons.utensils, color: AppColors.red600, size: 20),
      );
    }
    return Container(
      width: 44,
      height: 44,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark
            ? AppColors.darkCardElevated
            : AppColors.lightGray,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Image.asset(
        assetPath,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) =>
            const Icon(LucideIcons.utensils, color: AppColors.red600, size: 20),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final lang = context.watch<InventoryBloc>().state.currentLang;

    return BlocProvider.value(
      value: _cubit,
      child: Scaffold(
        backgroundColor: theme.scaffoldBackgroundColor,
        appBar: AppBar(
          title: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Smart Fridge Scanner',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w700,
                  fontSize: 18,
                ),
              ),
              Text(
                'AI-assisted ingredient recognition',
                style: TextStyle(
                  fontFamily: 'LeagueSpartan',
                  fontSize: 12,
                  color: AppColors.textGray,
                ),
              ),
            ],
          ),
          actions: [
            IconButton(
              tooltip: 'AI Engine Settings',
              icon: const Icon(LucideIcons.settings2, size: 20),
              onPressed: _openApiKeySettings,
            ),
          ],
        ),
        body: BlocBuilder<FridgeScannerCubit, FridgeScannerState>(
          builder: (context, state) {
            switch (state.status) {
              case FridgeScannerStatus.initial:
              case FridgeScannerStatus.checkingPermission:
                return const Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircularProgressIndicator(color: AppColors.red600),
                      SizedBox(height: 16),
                      Text('Preparing camera...'),
                    ],
                  ),
                );
              case FridgeScannerStatus.permissionDenied:
                return _buildPermissionDeniedView(state);
              case FridgeScannerStatus.cameraReady:
                return _buildCameraReadyView();
              case FridgeScannerStatus.cameraUnavailable:
                return _buildCameraUnavailableView();
              case FridgeScannerStatus.analyzing:
                return _buildAnalyzingView(state, lang);
              case FridgeScannerStatus.reviewing:
                return _buildReviewingView(state, lang);
              case FridgeScannerStatus.confirmed:
                return _buildConfirmedView(state);
              case FridgeScannerStatus.error:
                return _buildErrorView(state);
            }
          },
        ),
      ),
    );
  }

  Widget _buildPermissionDeniedView(FridgeScannerState state) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.red600.withOpacity(0.12),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                LucideIcons.cameraOff,
                size: 44,
                color: AppColors.red600,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Camera Permission Needed',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10),
            Text(
              state.isPermanentlyDenied
                  ? 'Camera access is permanently denied in system settings. You can enable it in Settings, or import a fridge photo from your gallery instead.'
                  : 'Allow camera access to scan your fridge shelves, or choose an existing photo from your gallery.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: state.isPermanentlyDenied
                    ? openAppSettings
                    : _initCameraFlow,
                icon: Icon(
                  state.isPermanentlyDenied
                      ? LucideIcons.settings
                      : LucideIcons.camera,
                ),
                label: Text(
                  state.isPermanentlyDenied
                      ? 'Open App Settings'
                      : 'Allow Camera Access',
                ),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _pickFromGallery,
                icon: const Icon(LucideIcons.image),
                label: const Text('Pick Photo from Gallery'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            TextButton.icon(
              onPressed: _runSampleFridgeDemo,
              icon: const Icon(LucideIcons.sparkles, size: 18),
              label: const Text('Try Sample Fridge Demo'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Return to Manual Entry'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCameraReadyView() {
    final controller = _cameraController;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
      child: Column(
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (controller != null && controller.value.isInitialized)
                    CameraPreview(controller)
                  else
                    Container(color: Colors.black),
                  // Subtle AR-style viewfinder framing corners
                  IgnorePointer(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: CustomPaint(painter: _ViewfinderFramePainter()),
                    ),
                  ),
                  Positioned(
                    top: 16,
                    left: 16,
                    right: 16,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.58),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            LucideIcons.scanLine,
                            color: Colors.white,
                            size: 16,
                          ),
                          SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              'Frame fridge shelves clearly in good lighting',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontFamily: 'Poppins',
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _circleAction(
                icon: LucideIcons.image,
                label: 'Gallery',
                onTap: _pickFromGallery,
              ),
              GestureDetector(
                onTap: _isCapturing ? null : _captureFromCamera,
                child: Container(
                  width: 74,
                  height: 74,
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.red600, width: 3.5),
                  ),
                  child: Container(
                    decoration: const BoxDecoration(
                      color: AppColors.red600,
                      shape: BoxShape.circle,
                    ),
                    child: _isCapturing
                        ? const Padding(
                            padding: EdgeInsets.all(18),
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2.5,
                            ),
                          )
                        : const Icon(
                            LucideIcons.camera,
                            color: Colors.white,
                            size: 30,
                          ),
                  ),
                ),
              ),
              _circleAction(
                icon: LucideIcons.sparkles,
                label: 'Sample',
                onTap: _runSampleFridgeDemo,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCameraUnavailableView() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.red600.withOpacity(0.18),
                    AppColors.orange.withOpacity(0.16),
                  ],
                ),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                LucideIcons.scanLine,
                size: 48,
                color: AppColors.red600,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Scan Your Refrigerator',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10),
            Text(
              'Live camera preview is unavailable on this device. Import a fridge photo from your gallery or explore the interactive AR-style overlay with our sample fridge.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: isDark ? AppColors.darkTextSecondary : AppColors.textGray,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 26),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                key: const Key('scanner_pick_gallery_btn'),
                onPressed: _pickFromGallery,
                icon: const Icon(LucideIcons.image),
                label: const Text('Import Fridge Photo'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 15),
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                key: const Key('scanner_sample_demo_btn'),
                onPressed: _runSampleFridgeDemo,
                icon: const Icon(LucideIcons.sparkles, color: AppColors.red600),
                label: const Text('Try Sample Fridge Demo'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  side: const BorderSide(color: AppColors.red600),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Switch to Manual Entry'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAnalyzingView(FridgeScannerState state, String lang) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          if (state.capturedImageBytes != null)
            Expanded(
              child: FridgeSpatialOverlay(
                imageBytes: state.capturedImageBytes!,
                detections: const [],
                langCode: lang,
                isScanning: true,
              ),
            ),
          const SizedBox(height: 20),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.red600.withOpacity(0.25)),
            ),
            child: const Row(
              children: [
                SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: AppColors.red600,
                  ),
                ),
                SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Identifying visible ingredients...',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Locating items & matching against ChefKit inventory',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textGray,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReviewingView(FridgeScannerState state, String lang) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Column(
      children: [
        // Top interactive 2D spatial overlay
        if (state.capturedImageBytes != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 10),
            child: SizedBox(
              height: 300,
              width: double.infinity,
              child: FridgeSpatialOverlay(
                imageBytes: state.capturedImageBytes!,
                detections: state.detections,
                selectedDetectionId: state.selectedDetectionId,
                langCode: lang,
                onTapDetection: _cubit.selectDetection,
              ),
            ),
          ),

        // Engine metadata & status bar
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  '${state.detections.length} detected · ${state.readyToAddCount} selected',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                    fontFamily: 'Poppins',
                  ),
                ),
              ),
              if (state.engineName != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: state.isDemoMode
                        ? AppColors.orange.withOpacity(0.16)
                        : AppColors.success1.withOpacity(0.16),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    state.latencyMs != null
                        ? '${state.engineName} · ${(state.latencyMs! / 1000).toStringAsFixed(1)}s'
                        : state.engineName!,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: state.isDemoMode
                          ? AppColors.orange
                          : AppColors.green,
                    ),
                  ),
                ),
            ],
          ),
        ),

        if (state.notice != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.orange.withOpacity(0.12),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.orange.withOpacity(0.35)),
              ),
              child: Row(
                children: [
                  const Icon(
                    LucideIcons.info,
                    size: 16,
                    color: AppColors.orange,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      state.notice!,
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
          ),

        const SizedBox(height: 8),

        // Editable detections list
        Expanded(
          child: state.detections.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          LucideIcons.searchX,
                          size: 40,
                          color: AppColors.textGray,
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'No recognizable ingredients found',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Try better lighting, move closer to one shelf, or add ingredients manually.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 13,
                            color: AppColors.textGray,
                          ),
                        ),
                        const SizedBox(height: 14),
                        OutlinedButton.icon(
                          onPressed: () => _openCatalogPicker(),
                          icon: const Icon(LucideIcons.plus),
                          label: const Text('Add Ingredient Manually'),
                        ),
                      ],
                    ),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                  itemCount: state.detections.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (ctx, index) {
                    final det = state.detections[index];
                    return _buildDetectionTile(det, state, lang, isDark);
                  },
                ),
        ),

        // Confirmation bottom bar
        Container(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
          decoration: BoxDecoration(
            color: theme.cardColor,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.08),
                blurRadius: 12,
                offset: const Offset(0, -3),
              ),
            ],
          ),
          child: Row(
            children: [
              OutlinedButton.icon(
                key: const Key('scanner_add_missing_btn'),
                onPressed: () => _openCatalogPicker(),
                icon: const Icon(LucideIcons.plus, size: 18),
                label: const Text('Missing'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 14,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                tooltip: 'Retake Scan',
                onPressed: () => _cubit.resetToCapture(hasCamera: _hasCamera),
                icon: const Icon(LucideIcons.rotateCcw),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton.icon(
                  key: const Key('scanner_confirm_add_btn'),
                  onPressed: state.readyToAddCount == 0
                      ? null
                      : () => _cubit.confirmAndAddToInventory(
                          context.read<InventoryBloc>(),
                        ),
                  icon: const Icon(LucideIcons.check),
                  label: Text(
                    state.readyToAddCount == 0
                        ? 'Select items to add'
                        : 'Add ${state.readyToAddCount} to Inventory',
                  ),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDetectionTile(
    DetectedIngredient det,
    FridgeScannerState state,
    String lang,
    bool isDark,
  ) {
    final isFocused = det.id == state.selectedDetectionId;
    final pct = (det.confidence * 100).round();

    return GestureDetector(
      onTap: () => _cubit.selectDetection(det.id),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkCard : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isFocused
                ? AppColors.red600
                : det.isUncertain
                ? AppColors.orange.withOpacity(0.55)
                : (isDark ? AppColors.darkBorder : Colors.grey.shade200),
            width: isFocused ? 1.8 : 1.0,
          ),
        ),
        child: Row(
          children: [
            Checkbox(
              value: det.isSelected,
              activeColor: AppColors.success1,
              onChanged: det.isAlreadyInInventory || !det.isMatched
                  ? null
                  : (_) => _cubit.toggleDetection(det.id),
            ),
            _ingredientThumb(det.imageUrl),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          det.displayName(lang),
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                            fontFamily: 'Poppins',
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (det.instanceCount > 1) ...[
                        const SizedBox(width: 6),
                        Text(
                          '×${det.instanceCount}',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textGray,
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 3),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: [
                      if (det.isAlreadyInInventory)
                        _statusBadge(
                          'Already in inventory',
                          const Color(0xFF64748B),
                        )
                      else if (!det.isMatched)
                        _statusBadge(
                          'Not in catalog · Tap edit',
                          AppColors.orange,
                        )
                      else if (det.isUncertain)
                        _statusBadge(
                          'Uncertain ($pct%) · Verify',
                          AppColors.orange,
                        )
                      else if (det.isManuallyAdded)
                        _statusBadge('Added manually', AppColors.red600)
                      else
                        _statusBadge('$pct% match', AppColors.green),
                    ],
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Edit / Remap ingredient',
              icon: const Icon(LucideIcons.pencil, size: 18),
              onPressed: () => _openCatalogPicker(remapDetectionId: det.id),
            ),
            IconButton(
              tooltip: 'Remove detection',
              icon: const Icon(
                LucideIcons.trash2,
                size: 18,
                color: AppColors.red600,
              ),
              onPressed: () => _cubit.removeDetection(det.id),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statusBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.14),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildConfirmedView(FridgeScannerState state) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: AppColors.success1.withOpacity(0.15),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                LucideIcons.checkCircle2,
                size: 54,
                color: AppColors.success1,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Added ${state.confirmedAddedCount} Ingredient${state.confirmedAddedCount == 1 ? '' : 's'}!',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10),
            Text(
              'Your ChefKit inventory is updated. Ready to discover recipes using what is in your fridge?',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 28),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                key: const Key('scanner_discover_recipes_btn'),
                onPressed: _openRecipeDiscovery,
                icon: const Icon(LucideIcons.chefHat),
                label: const Text('Discover Recipes Now'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 15),
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () => Navigator.pop(context),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: const Text('Back to Inventory'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorView(FridgeScannerState state) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.orange.withOpacity(0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(
                state.isApiKeyMissingError
                    ? LucideIcons.keyRound
                    : LucideIcons.alertTriangle,
                size: 44,
                color: AppColors.orange,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              state.isApiKeyMissingError
                  ? 'Gemini API Key Required'
                  : 'Scan Could Not Complete',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10),
            Text(
              state.errorMessage ?? 'Something went wrong while scanning.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 24),
            if (state.isApiKeyMissingError) ...[
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _openApiKeySettings,
                  icon: const Icon(LucideIcons.key),
                  label: const Text('Configure Free Gemini API Key'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _runSampleFridgeDemo,
                  icon: const Icon(LucideIcons.sparkles, color: AppColors.red600),
                  label: const Text('Try Offline Sample Fridge Demo'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
              ),
            ] else ...[
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    if (state.capturedImageBytes != null) {
                      _cubit.analyzeImage(
                        imageBytes: state.capturedImageBytes!,
                        catalog: _getFullCatalog(),
                        existingInventoryKeys: _getExistingKeys(),
                      );
                    } else {
                      _cubit.resetToCapture(hasCamera: _hasCamera);
                    }
                  },
                  icon: const Icon(LucideIcons.refreshCw),
                  label: const Text('Retry Scan'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _pickFromGallery,
                  icon: const Icon(LucideIcons.image),
                  label: const Text('Choose Another Photo'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 10),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Add Ingredients Manually'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _circleAction({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkCard : AppColors.lightGray,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 22),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }
}

class _ViewfinderFramePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.85)
      ..strokeWidth = 3.2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    const len = 28.0;
    // Top-left
    canvas.drawLine(Offset.zero, const Offset(len, 0), paint);
    canvas.drawLine(Offset.zero, const Offset(0, len), paint);
    // Top-right
    canvas.drawLine(Offset(size.width, 0), Offset(size.width - len, 0), paint);
    canvas.drawLine(Offset(size.width, 0), Offset(size.width, len), paint);
    // Bottom-left
    canvas.drawLine(Offset(0, size.height), Offset(len, size.height), paint);
    canvas.drawLine(Offset(0, size.height), Offset(0, size.height - len), paint);
    // Bottom-right
    canvas.drawLine(
      Offset(size.width, size.height),
      Offset(size.width - len, size.height),
      paint,
    );
    canvas.drawLine(
      Offset(size.width, size.height),
      Offset(size.width, size.height - len),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
