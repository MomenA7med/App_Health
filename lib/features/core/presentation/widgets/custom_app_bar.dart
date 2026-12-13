import 'package:app_health/apis/_base/dio_api_manager.dart';
import 'package:app_health/core/usecase.dart';
import 'package:app_health/features/addresses/data/datasources/addresses_api_manager.dart';
import 'package:app_health/features/addresses/data/repositories/addresses_repository.dart';
import 'package:app_health/features/addresses/domain/usecases/get_user_addresses_use_case.dart';
import 'package:app_health/logic/user_manager.dart';
import 'package:app_health/res/app_asset_paths.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:app_health/res/app_colors.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final BuildContext? context;
  final GlobalKey<ScaffoldState>? scaffoldKey;
  final String? screenTitle;
  final List<Widget>? actionsWidget;
  final bool showLocation;
  final String? locationText;
  final VoidCallback? onLocationTap;
  final bool showBackButton;
  final VoidCallback? onBackTap;
  final Color? backgroundColor;
  final double elevation;
  final bool centerTitle;
  final Widget? customTitleWidget;
  final double? preferredHeight;

  const CustomAppBar({
    super.key,
    this.context,
    this.scaffoldKey,
    this.screenTitle,
    this.actionsWidget,
    this.showLocation = false,
    this.locationText,
    this.onLocationTap,
    this.showBackButton = true,
    this.onBackTap,
    this.backgroundColor,
    this.elevation = 0,
    this.centerTitle = true,
    this.customTitleWidget,
    this.preferredHeight,
  });

  @override
  Size get preferredSize => Size.fromHeight(preferredHeight ?? 56.h);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: backgroundColor ?? Colors.white,
      elevation: elevation,
      centerTitle: centerTitle,
      automaticallyImplyLeading: false,
      leadingWidth: showBackButton ? 64.w : null,
      leading: showBackButton ? _buildBackButton(context) : null,
      title: _buildTitle(context),
      actions: actionsWidget,
    );
  }

  Widget _buildBackButton(BuildContext context) {
    return Padding(
      padding: EdgeInsetsDirectional.only(start: 20.w),
      child: Center(
        child: InkWell(
          onTap:
              onBackTap ??
              () {
                if (Navigator.of(context).canPop()) {
                  Navigator.of(context).pop();
                } else {
                  context.pop();
                }
              },
          borderRadius: BorderRadius.circular(20.r),
          child: Container(
            width: 40.r,
            height: 40.r,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
              border: Border.all(color: AppColors.borderLight),
            ),
            child: Icon(
              Icons.arrow_back_ios_rounded,
              size: 16.r,
              color: AppColors.buttonBlackTextColor,
            ),
          ),
        ),
      ),
    );
  }

  Widget? _buildTitle(BuildContext context) {
    if (customTitleWidget != null) {
      return customTitleWidget;
    }
    if (showLocation) {
      return _buildLocationWidget(context);
    }
    if (screenTitle != null && screenTitle!.isNotEmpty) {
      return Text(
        screenTitle!,
        style: TextStyle(
          fontSize: 18.sp,
          fontWeight: FontWeight.bold,
          color: AppColors.buttonBlackTextColor,
        ),
      );
    }
    return null;
  }

  Widget _buildLocationWidget(BuildContext context) {
    return _AppBarLocationWidget(
      fallbackText: locationText,
      onTap: onLocationTap,
    );
  }
}

/// Shows the user's default address (the saved address with
/// `isCurrentLocation == true`) and updates when another address is picked.
class _AppBarLocationWidget extends StatefulWidget {
  final String? fallbackText;
  final VoidCallback? onTap;

  const _AppBarLocationWidget({this.fallbackText, this.onTap});

  @override
  State<_AppBarLocationWidget> createState() => _AppBarLocationWidgetState();
}

class _AppBarLocationWidgetState extends State<_AppBarLocationWidget> {
  /// Load the default address once per app session, not on every screen.
  static bool _defaultAddressLoaded = false;

  UserMangers? get _userManager =>
      GetIt.I.isRegistered<UserMangers>() ? GetIt.I<UserMangers>() : null;

  @override
  void initState() {
    super.initState();
    _loadDefaultAddress();
  }

  Future<void> _loadDefaultAddress() async {
    final userManager = _userManager;
    if (_defaultAddressLoaded ||
        userManager == null ||
        !userManager.isLoggedIn() ||
        !GetIt.I.isRegistered<DioApiManager>()) {
      return;
    }
    _defaultAddressLoaded = true;
    final repository = AddressesRepository(
      AddressesApiManager(GetIt.I<DioApiManager>()),
    );
    final result = await GetUserAddressesUseCase(repository)(NoParams());
    result.fold(
      (_) => _defaultAddressLoaded = false, // retry on the next screen
      (response) {
        final items = response.data.items;
        final defaultAddress =
            items.where((a) => a.isCurrentLocation).firstOrNull ??
            items
                .where((a) => a.id == response.data.defaultAddressId)
                .firstOrNull;
        if (defaultAddress != null) {
          userManager.setAddress(defaultAddress.displayLocation);
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final userManager = _userManager;
    if (userManager == null) {
      return _buildRow(widget.fallbackText ?? 'مدينة نصر، القاهرة');
    }
    return ValueListenableBuilder<String>(
      valueListenable: userManager.addressNotifier,
      builder: (context, address, _) => _buildRow(
        address.isNotEmpty
            ? address
            : (widget.fallbackText ?? 'مدينة نصر، القاهرة'),
      ),
    );
  }

  Widget _buildRow(String location) {
    return InkWell(
      onTap: widget.onTap,
      borderRadius: BorderRadius.circular(20.r),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SvgPicture.asset(
              AppAssetPaths.locationIcon,
              width: 20.r,
              height: 20.r,
              colorFilter: const ColorFilter.mode(
                AppColors.colorPrimary,
                BlendMode.srcIn,
              ),
            ),
            SizedBox(width: 4.w),
            Flexible(
              child: Text(
                location,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w500,
                  color: AppColors.buttonBlackTextColor,
                ),
              ),
            ),
            SizedBox(width: 4.w),
            const Icon(
              Icons.keyboard_arrow_down_rounded,
              size: 18,
              color: AppColors.textMuted,
            ),
          ],
        ),
      ),
    );
  }
}
