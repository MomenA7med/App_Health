import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:app_health/features/core/presentation/widgets/custom_app_bar.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:app_health/core/extensions/extension_localization.dart';
import 'package:app_health/features/send_prescription/presentation/screens/review_prescription_screen.dart';
import 'package:app_health/features/send_prescription/presentation/screens/send_prescription_screen.dart';
import 'package:app_health/res/app_asset_paths.dart';
import 'package:app_health/res/app_colors.dart';
import 'package:app_health/utils/locale/app_localization_keys.dart';

class CapturePrescriptionScreen extends StatefulWidget {
  final String? preselectedPharmacyId;
  final List<String>? existingImagePaths;
  final bool isAddingPhoto;
  final ImagePicker? imagePicker;
  final CameraController? cameraController;

  const CapturePrescriptionScreen({
    super.key,
    this.preselectedPharmacyId,
    this.existingImagePaths,
    this.isAddingPhoto = false,
    this.imagePicker,
    this.cameraController,
  });

  static const String routeName = '/capture-prescription';

  static void open(
    BuildContext context, {
    String? preselectedPharmacyId,
    List<String>? existingImagePaths,
    bool isAddingPhoto = false,
  }) {
    context.push(
      routeName,
      extra: {
        'preselectedPharmacyId': preselectedPharmacyId,
        'existingImagePaths': existingImagePaths,
        'isAddingPhoto': isAddingPhoto,
      },
    );
  }

  @override
  State<CapturePrescriptionScreen> createState() =>
      _CapturePrescriptionScreenState();
}

class _CapturePrescriptionScreenState extends State<CapturePrescriptionScreen>
    with WidgetsBindingObserver {
  CameraController? _controller;
  bool _isInitializing = false;
  bool _isTakingPhoto = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (widget.cameraController != null) {
      _controller = widget.cameraController;
    } else {
      _initCamera();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    if (widget.cameraController == null) {
      _controller?.dispose();
    }
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused) {
      _stopCamera();
    } else if (state == AppLifecycleState.resumed) {
      if (ModalRoute.of(context)?.isCurrent == true) {
        _initCamera();
      }
    }
  }

  Future<void> _stopCamera() async {
    final controller = _controller;
    if (controller == null) return;

    // Remove CameraPreview from the tree first, and only dispose the
    // controller after that frame. Disposing while the preview is still
    // mounted makes it call buildPreview() on a disposed controller.
    if (mounted) {
      setState(() => _controller = null);
      await SchedulerBinding.instance.endOfFrame;
    } else {
      _controller = null;
    }

    try {
      await controller.dispose();
    } catch (e) {
      debugPrint('Error disposing camera: $e');
    }
  }

  Future<void> _initCamera() async {
    if (_isInitializing) return;
    _isInitializing = true;
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        if (mounted) setState(() => _isInitializing = false);
        return;
      }

      final rearCamera = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );

      final controller = CameraController(
        rearCamera,
        ResolutionPreset.high,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.jpeg,
      );

      await controller.initialize();
      // The screen may have been left (or the app paused) while the camera
      // was starting: don't attach a controller nobody will dispose.
      final isVisible = mounted && ModalRoute.of(context)?.isCurrent != false;
      if (isVisible && _controller == null) {
        setState(() {
          _controller = controller;
          _isInitializing = false;
        });
      } else {
        await controller.dispose();
        if (mounted) setState(() => _isInitializing = false);
      }
    } catch (e) {
      debugPrint('Error initializing in-frame camera: $e');
      if (mounted) {
        setState(() => _isInitializing = false);
      }
    }
  }

  Future<void> _onCapture() async {
    if (_isTakingPhoto) return;
    _isTakingPhoto = true;
    try {
      String? capturedPath;
      if (_controller != null && _controller!.value.isInitialized) {
        final XFile photo = await _controller!.takePicture();
        capturedPath = photo.path;
      } else {
        // Fallback using image_picker (e.g. simulator without camera hardware)
        final picker = widget.imagePicker ?? ImagePicker();
        final XFile? photo = await picker.pickImage(
          source: ImageSource.camera,
          preferredCameraDevice: CameraDevice.rear,
        );
        capturedPath = photo?.path;
      }

      if (capturedPath != null && mounted) {
        final List<String> updatedImages = [
          ...?widget.existingImagePaths,
          capturedPath,
        ];

        await _stopCamera();

        if (!mounted) return;

        if (widget.isAddingPhoto) {
          Navigator.of(context).pop(updatedImages);
        } else {
          await ReviewPrescriptionScreen.open(
            context,
            imagePath: updatedImages.first,
            imagePaths: updatedImages,
            preselectedPharmacyId: widget.preselectedPharmacyId,
          );
          if (mounted) {
            _initCamera();
          }
        }
      }
    } catch (e) {
      debugPrint('Error taking photo: $e');
    } finally {
      if (mounted) {
        setState(() => _isTakingPhoto = false);
      }
    }
  }

  Future<void> _onOpenGallery() async {
    try {
      final picker = widget.imagePicker ?? ImagePicker();
      final List<XFile> images = await picker.pickMultiImage();
      if (images.isNotEmpty && mounted) {
        final paths = images.map((f) => f.path).toList();
        final List<String> updatedImages = [
          ...?widget.existingImagePaths,
          ...paths,
        ];

        await _stopCamera();

        if (!mounted) return;

        if (widget.isAddingPhoto) {
          Navigator.of(context).pop(updatedImages);
        } else {
          await ReviewPrescriptionScreen.open(
            context,
            imagePath: updatedImages.first,
            imagePaths: updatedImages,
            preselectedPharmacyId: widget.preselectedPharmacyId,
          );
          if (mounted) {
            _initCamera();
          }
        }
      }
    } catch (e) {
      debugPrint('Error picking images from gallery: $e');
    }
  }

  Future<void> _onContinueWithoutPrescription() async {
    await _stopCamera();
    if (!mounted) return;
    await SendPrescriptionScreen.open(
      context,
      isWithoutPrescription: true,
      preselectedPharmacyId: widget.preselectedPharmacyId,
    );
    if (mounted) {
      _initCamera();
    }
  }

  Widget _buildCorner({required bool isTop, required bool isLeft}) {
    return Container(
      width: 24.w,
      height: 24.h,
      decoration: BoxDecoration(
        border: Border(
          top: isTop
              ? const BorderSide(color: AppColors.colorPrimary, width: 2.5)
              : BorderSide.none,
          bottom: !isTop
              ? const BorderSide(color: AppColors.colorPrimary, width: 2.5)
              : BorderSide.none,
          left: isLeft
              ? const BorderSide(color: AppColors.colorPrimary, width: 2.5)
              : BorderSide.none,
          right: !isLeft
              ? const BorderSide(color: AppColors.colorPrimary, width: 2.5)
              : BorderSide.none,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isCameraActive =
        _controller != null && _controller!.value.isInitialized;

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: CustomAppBar(
        showLocation: false,
        screenTitle: context.translate(LocalizationKeys.capturePrescription),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 0),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  context.translate(LocalizationKeys.prescriptionCaptureHint),
                  style: TextStyle(
                    fontSize: 14.sp,
                    height: 24 / 14,
                    color: AppColors.labelSubtitle,
                  ),
                ),
              ),
            ),

            // Camera Viewfinder Box (with live camera preview inside)
            Expanded(
              child: Padding(
                padding: EdgeInsets.all(20.r),
                child: GestureDetector(
                  onTap: _onCapture,
                  child: Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: AppColors.hospitalSurfaceMuted,
                      borderRadius: BorderRadius.circular(32.r),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(32.r),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          // 1. Live camera preview inside the box
                          if (isCameraActive)
                            SizedBox.expand(
                              child: FittedBox(
                                fit: BoxFit.cover,
                                child: SizedBox(
                                  width:
                                      _controller!.value.previewSize?.height ??
                                      1,
                                  height:
                                      _controller!.value.previewSize?.width ??
                                      1,
                                  child: CameraPreview(_controller!),
                                ),
                              ),
                            )
                          else
                            Container(
                              color: AppColors.hospitalSurfaceMuted,
                              child: Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.document_scanner_rounded,
                                      size: 64.r,
                                      color: AppColors.textMuted,
                                    ),
                                    SizedBox(height: 12.h),
                                    Text(
                                      context.translate(
                                        LocalizationKeys.takePrescriptionPhoto,
                                      ),
                                      style: TextStyle(
                                        fontSize: 14.sp,
                                        fontWeight: FontWeight.w500,
                                        color: AppColors.labelSubtitle,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),

                          // 2. Viewfinder corner marks
                          Positioned(
                            top: 24.h,
                            left: 24.w,
                            child: _buildCorner(isTop: true, isLeft: true),
                          ),
                          Positioned(
                            top: 24.h,
                            right: 24.w,
                            child: _buildCorner(isTop: true, isLeft: false),
                          ),
                          Positioned(
                            bottom: 24.h,
                            left: 24.w,
                            child: _buildCorner(isTop: false, isLeft: true),
                          ),
                          Positioned(
                            bottom: 24.h,
                            right: 24.w,
                            child: _buildCorner(isTop: false, isLeft: false),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // Camera Controls Row: capture centered, gallery on the left
            Padding(
              padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 16.h),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Spacer to balance
                  SizedBox(width: 44.r),

                  // Center Big Capture Button
                  GestureDetector(
                    onTap: _onCapture,
                    child: Container(
                      width: 76.r,
                      height: 76.r,
                      padding: EdgeInsets.all(4.r),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.colorPrimary,
                          width: 3.0,
                        ),
                      ),
                      child: Container(
                        decoration: const BoxDecoration(
                          color: AppColors.colorPrimary,
                          shape: BoxShape.circle,
                        ),
                        child: _isTakingPhoto
                            ? const Center(
                                child: CircularProgressIndicator(
                                  color: AppColors.white,
                                  strokeWidth: 2.5,
                                ),
                              )
                            : null,
                      ),
                    ),
                  ),

                  // Open Gallery
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: _onOpenGallery,
                    child: Container(
                      width: 44.r,
                      height: 44.r,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.cardBorder),
                      ),
                      padding: EdgeInsets.all(10.r),
                      child: SvgPicture.asset(
                        AppAssetPaths.galleryIcon,
                        colorFilter: const ColorFilter.mode(
                          AppColors.chatBrandText,
                          BlendMode.srcIn,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Bottom CTA: Continue without prescription
            Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: AppColors.cardBorder)),
              ),
              child: InkWell(
                onTap: _onContinueWithoutPrescription,
                splashFactory: NoSplash.splashFactory,
                highlightColor: Colors.transparent,
                child: Container(
                  height: 64.h,
                  alignment: Alignment.center,
                  child: Text(
                    context.translate(
                      LocalizationKeys.continueWithoutPrescription,
                    ),
                    style: TextStyle(
                      fontSize: 16.sp,
                      height: 26 / 16,
                      fontWeight: FontWeight.w500,
                      color: AppColors.chatBrandText,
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
}
