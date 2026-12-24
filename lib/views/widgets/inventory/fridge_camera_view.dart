import 'package:camera/camera.dart';
import 'package:chefkit/common/constants.dart';
import 'package:chefkit/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

/// Live preview with the shutter, the gallery and the sample photo.
class FridgeCameraView extends StatefulWidget {
  final CameraController controller;
  final Future<void> Function() onTakePhoto;
  final VoidCallback onChoosePhoto;
  final VoidCallback onUseSample;

  const FridgeCameraView({
    super.key,
    required this.controller,
    required this.onTakePhoto,
    required this.onChoosePhoto,
    required this.onUseSample,
  });

  @override
  State<FridgeCameraView> createState() => _FridgeCameraViewState();
}

class _FridgeCameraViewState extends State<FridgeCameraView> {
  bool _isBusy = false;

  Future<void> _shoot() async {
    setState(() => _isBusy = true);
    await widget.onTakePhoto();
    if (mounted) setState(() => _isBusy = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    // The sensor reports a landscape size even when the phone is upright.
    final sensor = widget.controller.value.previewSize!;
    final isPortrait =
        MediaQuery.orientationOf(context) == Orientation.portrait;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: Column(
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: ColoredBox(
                color: Colors.black,
                child: SizedBox.expand(
                  child: FittedBox(
                    child: SizedBox(
                      width: isPortrait ? sensor.height : sensor.width,
                      height: isPortrait ? sensor.width : sensor.height,
                      child: CameraPreview(widget.controller),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            l10n.scannerFrameHint,
            textAlign: TextAlign.center,
            style: TextStyle(color: context.mutedText),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _SideAction(
                  icon: Icons.photo_library_outlined,
                  label: l10n.photos,
                  onPressed: _isBusy ? null : widget.onChoosePhoto,
                ),
              ),
              SizedBox.square(
                dimension: 76,
                child: IconButton.filled(
                  tooltip: l10n.takePhoto,
                  onPressed: _isBusy ? null : _shoot,
                  style: IconButton.styleFrom(
                    backgroundColor: AppColors.brandDeep,
                    foregroundColor: Colors.white,
                    side: BorderSide(color: context.brandTint, width: 5),
                  ),
                  icon: _isBusy
                      ? const CircularProgressIndicator()
                      : const Icon(Icons.photo_camera, size: 32),
                ),
              ),
              Expanded(
                child: _SideAction(
                  icon: Icons.kitchen_outlined,
                  label: l10n.samplePhoto,
                  onPressed: _isBusy ? null : widget.onUseSample,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SideAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onPressed;

  const _SideAction({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) => Center(
    child: TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: Theme.of(context).textTheme.titleLarge?.color,
        minimumSize: const Size(72, 56),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 4,
        children: [
          Icon(icon, size: 26),
          Text(label, textAlign: TextAlign.center),
        ],
      ),
    ),
  );
}
