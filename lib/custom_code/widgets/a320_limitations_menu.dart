// Automatic FlutterFlow imports
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import 'index.dart'; // Imports other custom widgets
import '/custom_code/actions/index.dart'; // Imports custom actions
import 'package:flutter/material.dart' hide RepeatMode;
// Begin custom widget code
// DO NOT REMOVE OR MODIFY THE CODE ABOVE!

import 'dart:async';
import 'dart:ui' as ui;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

class A320LimitationsMenu extends StatefulWidget {
  const A320LimitationsMenu({
    super.key,
    this.width,
    this.height,
    this.onSpeedsTap,
    this.onPressTap,
    this.onAirTap,
    this.onFuelTap,
    this.onHydTap,
    this.onElecTap,
    this.onWeightTap,
    this.onAutopilotTap,
    this.onAutolandTap,
    this.onControlsTap,
    this.onApuTap,
    this.onNavTap,
    this.onOxygenTap,
    this.onBrakesTap,
    this.onPowerTap,
    this.onAirportTap,
    this.onOpsTap,
    this.onPrivacyPolicyTap,
    this.onTermsOfUseTap,
    this.onContactUsTap,
  });

  final double? width;
  final double? height;

  final Future Function()? onSpeedsTap;
  final Future Function()? onPressTap;
  final Future Function()? onAirTap;
  final Future Function()? onFuelTap;
  final Future Function()? onHydTap;
  final Future Function()? onElecTap;
  final Future Function()? onWeightTap;
  final Future Function()? onAutopilotTap;
  final Future Function()? onAutolandTap;
  final Future Function()? onControlsTap;
  final Future Function()? onApuTap;
  final Future Function()? onNavTap;
  final Future Function()? onOxygenTap;
  final Future Function()? onBrakesTap;
  final Future Function()? onPowerTap;
  final Future Function()? onAirportTap;
  final Future Function()? onOpsTap;

  // Paywall legal & support actions
  final Future Function()? onPrivacyPolicyTap;
  final Future Function()? onTermsOfUseTap;
  final Future Function()? onContactUsTap;

  @override
  State<A320LimitationsMenu> createState() => _A320LimitationsMenuState();
}

class _A320LimitationsMenuState extends State<A320LimitationsMenu> {
  // RevenueCat Config (A320 Instructor)
  static const String _kAppleApiKey = 'appl_VShXLzeExSMiWUDhPlQOTIMETye';
  static const String _kProEntitlementId = 'a320_instructor_pro';
  static const String _kDefaultLifetimePackageId = '\u0024rc_lifetime';
  static const String _kDirectProductId = 'com.a320instructor.lifetime';

  // Design Palette (A320 Instructor Gradient & Cockpit Blue)
  static const Color _kBgTop = Color(0xFF0F2027);
  static const Color _kBgMid = Color(0xFF203A43);
  static const Color _kBgBottom = Color(0xFF2C5364);
  static const Color _kCardBg = Color(0xFF14292E);
  static const Color _kBorderSlate = Color(0xFF2C4D5C);
  static const Color _kAccentBlue = Color(0xFF4B98FF);
  static const Color _kTextPrimary = Color(0xFFF8FAFC);
  static const Color _kTextSecondary = Color(0xFFA0B8C5);
  static const Color _kSuccessTeal = Color(0xFF34D399);

  // Persist confirmed purchase across widget rebuilds/navigation in session
  static bool _sessionProConfirmed = false;

  // Navigation & Pending Action
  bool _showPaywall = false;
  Future Function()? _pendingAction;

  // RevenueCat State
  bool _isPro = _sessionProConfirmed;
  bool _listenerAttached = false;
  bool _isLoadingOfferings = false;
  bool _isPurchasing = false;
  bool _isRestoring = false;
  Package? _lifetimePackage;
  StoreProduct? _directProduct;
  String? _livePriceString;
  String? _lastLoadError;

  // Toast State
  String? _toastMessage;
  Color _toastAccent = Colors.white;
  IconData _toastIcon = Icons.info_outline_rounded;
  Timer? _toastTimer;

  @override
  void initState() {
    super.initState();
    _initRevenueCatCheck();
  }

  @override
  void dispose() {
    _toastTimer?.cancel();
    if (_listenerAttached && !kIsWeb) {
      try {
        Purchases.removeCustomerInfoUpdateListener(_onCustomerInfoUpdated);
      } catch (_) {}
      _listenerAttached = false;
    }
    super.dispose();
  }

  // ===========================================================================
  // REVENUECAT SYNC & BULLETPROOF UNLOCK
  // ===========================================================================
  bool _hasProAccess(CustomerInfo info) {
    if (info.entitlements.active.containsKey(_kProEntitlementId)) {
      return true;
    }
    if (info.entitlements.active.isNotEmpty) {
      return true;
    }
    final String? loadedProductId =
        _lifetimePackage?.storeProduct.identifier ?? _directProduct?.identifier;
    if (info.allPurchasedProductIdentifiers.contains(_kDirectProductId) ||
        (loadedProductId != null &&
            info.allPurchasedProductIdentifiers.contains(loadedProductId))) {
      return true;
    }
    for (final StoreTransaction tx in info.nonSubscriptionTransactions) {
      if (tx.productIdentifier == _kDirectProductId ||
          (loadedProductId != null &&
              tx.productIdentifier == loadedProductId)) {
        return true;
      }
    }
    return false;
  }

  CustomerInfo? _extractCustomerInfo(dynamic result) {
    if (result is CustomerInfo) {
      return result;
    }
    try {
      final dynamic info = result.customerInfo;
      if (info is CustomerInfo) {
        return info;
      }
    } catch (_) {}
    return null;
  }

  void _onCustomerInfoUpdated(CustomerInfo info) {
    final bool hasPro = _hasProAccess(info);
    if (hasPro) {
      _sessionProConfirmed = true;
    }
    if (!mounted) return;
    if (hasPro || !_sessionProConfirmed) {
      if (_isPro != hasPro) {
        setState(() => _isPro = hasPro);
      }
    }
  }

  Future<void> _unlockProAccess({required String message}) async {
    _sessionProConfirmed = true;
    if (!mounted) return;
    HapticFeedback.heavyImpact();
    final Future Function()? nextAction = _showPaywall ? _pendingAction : null;
    setState(() {
      _isPro = true;
      _showPaywall = false;
      _pendingAction = null;
    });
    _showToast(message, isSuccess: true);
    if (nextAction != null) {
      await nextAction();
    }
  }

  Future<bool> _ensureConfigured() async {
    if (kIsWeb) return false;
    try {
      final bool configured = await Purchases.isConfigured;
      if (!configured) {
        await Purchases.configure(PurchasesConfiguration(_kAppleApiKey));
      }
      if (!_listenerAttached) {
        Purchases.addCustomerInfoUpdateListener(_onCustomerInfoUpdated);
        _listenerAttached = true;
      }
      return true;
    } catch (e) {
      _lastLoadError = 'Config error: $e';
      return false;
    }
  }

  Future<void> _initRevenueCatCheck() async {
    if (kIsWeb) return;
    if (!await _ensureConfigured()) return;
    await Future.wait([
      _refreshEntitlementStatus(forceFresh: true),
      _loadLifetimeOffering(),
    ]);
  }

  Future<bool> _refreshEntitlementStatus({bool forceFresh = false}) async {
    if (!await _ensureConfigured()) return _isPro;
    try {
      if (forceFresh) {
        try {
          await Purchases.invalidateCustomerInfoCache();
        } catch (_) {}
      }
      final CustomerInfo info = await Purchases.getCustomerInfo();
      final bool hasPro = _hasProAccess(info);
      if (hasPro) {
        _sessionProConfirmed = true;
      }
      if (mounted && (hasPro || !_sessionProConfirmed)) {
        setState(() => _isPro = hasPro);
      }
      return hasPro || _sessionProConfirmed;
    } catch (_) {
      return _isPro;
    }
  }

  Future<void> _loadLifetimeOffering() async {
    if (!await _ensureConfigured()) return;
    if (mounted) {
      setState(() {
        _isLoadingOfferings = true;
        _lastLoadError = null;
      });
    }
    try {
      final Offerings offerings = await Purchases.getOfferings();
      final Offering? targetOffering = offerings.current ??
          offerings.getOffering('default') ??
          (offerings.all.values.isNotEmpty ? offerings.all.values.first : null);

      if (targetOffering != null) {
        final Package? pkg = targetOffering.lifetime ??
            targetOffering.getPackage(_kDefaultLifetimePackageId) ??
            (targetOffering.availablePackages.isNotEmpty
                ? targetOffering.availablePackages.first
                : null);

        if (pkg != null && mounted) {
          setState(() {
            _lifetimePackage = pkg;
            _livePriceString = pkg.storeProduct.priceString;
            _lastLoadError = null;
          });
          return;
        }
      }

      final List<StoreProduct> directProducts = await Purchases.getProducts(
        [_kDirectProductId],
        productCategory: ProductCategory.nonSubscription,
      );

      if (directProducts.isNotEmpty && mounted) {
        setState(() {
          _directProduct = directProducts.first;
          _livePriceString = directProducts.first.priceString;
          _lastLoadError = null;
        });
        return;
      }

      _lastLoadError = 'Apple returned 0 products for $_kDirectProductId';
    } on PlatformException catch (e) {
      final String detail = e.message ?? e.details?.toString() ?? 'Load error';
      _lastLoadError = 'RC [${e.code}]: $detail';
    } catch (e) {
      _lastLoadError = 'Load error: $e';
    } finally {
      if (mounted) {
        setState(() => _isLoadingOfferings = false);
      }
    }
  }

  Future<void> _handlePurchaseLifetime() async {
    if (_isPurchasing || _isRestoring) return;
    if (kIsWeb) {
      _showToast('Purchases are available on iOS devices.');
      return;
    }

    HapticFeedback.mediumImpact();
    setState(() => _isPurchasing = true);

    try {
      if (_lifetimePackage == null && _directProduct == null) {
        await _loadLifetimeOffering();
      }
      final Package? pkg = _lifetimePackage;
      final StoreProduct? direct = _directProduct;

      if (pkg == null && direct == null) {
        if (mounted) {
          _showToast(
            _lastLoadError ??
                'Unable to load product right now. Please try again.',
            isError: true,
          );
        }
        return;
      }

      final dynamic purchaseResult = (pkg != null)
          ? await Purchases.purchasePackage(pkg)
          : await Purchases.purchaseStoreProduct(direct!);

      final CustomerInfo? directInfo = _extractCustomerInfo(purchaseResult);
      bool hasPro = directInfo != null && _hasProAccess(directInfo);
      if (!hasPro) {
        hasPro = await _refreshEntitlementStatus(forceFresh: true);
      }

      await _unlockProAccess(
        message: 'Lifetime Pro unlocked. Welcome aboard.',
      );
    } on PlatformException catch (e) {
      final PurchasesErrorCode code = PurchasesErrorHelper.getErrorCode(e);
      if (code == PurchasesErrorCode.productAlreadyPurchasedError) {
        try {
          await Purchases.invalidateCustomerInfoCache();
        } catch (_) {}
        try {
          final CustomerInfo restoredInfo = await Purchases.restorePurchases();
          if (_hasProAccess(restoredInfo)) {
            await _unlockProAccess(
              message: 'Purchase restored. Full access unlocked.',
            );
            return;
          }
        } catch (_) {}
      }
      if (code != PurchasesErrorCode.purchaseCancelledError && mounted) {
        final String errMsg = e.message ?? 'Please try again.';
        _showToast('Purchase error [${e.code}]: $errMsg', isError: true);
      }
    } catch (e) {
      if (mounted) {
        _showToast('Error: $e', isError: true);
      }
    } finally {
      if (mounted) {
        setState(() => _isPurchasing = false);
      }
    }
  }

  Future<void> _handleRestorePurchases() async {
    if (_isRestoring || _isPurchasing) return;
    if (kIsWeb) {
      _showToast('Restore is available on iOS devices.');
      return;
    }

    HapticFeedback.lightImpact();
    setState(() => _isRestoring = true);

    try {
      if (!await _ensureConfigured()) return;
      try {
        await Purchases.invalidateCustomerInfoCache();
      } catch (_) {}

      final CustomerInfo info = await Purchases.restorePurchases();
      final bool hasPro = _hasProAccess(info);
      if (!mounted) return;

      if (hasPro) {
        await _unlockProAccess(
          message: 'Purchase restored. Full access unlocked.',
        );
      } else {
        _showToast('No previous purchase found for this account.');
      }
    } catch (_) {
      if (mounted) {
        _showToast(
          'Restore failed. Check your connection and try again.',
          isError: true,
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isRestoring = false);
      }
    }
  }

  void _showToast(
    String message, {
    bool isSuccess = false,
    bool isError = false,
  }) {
    _toastTimer?.cancel();
    if (!mounted) return;
    setState(() {
      _toastMessage = message;
      _toastAccent = isSuccess
          ? _kSuccessTeal
          : isError
              ? const Color(0xFFFF5252)
              : _kTextPrimary;
      _toastIcon = isSuccess
          ? Icons.check_circle_outline_rounded
          : isError
              ? Icons.error_outline_rounded
              : Icons.info_outline_rounded;
    });
    _toastTimer = Timer(const Duration(seconds: 3), () {
      if (mounted) {
        setState(() => _toastMessage = null);
      }
    });
  }

  // ===========================================================================
  // ACCESS GATING (ALL 17 LIMITATIONS REQUIRE PRO)
  // ===========================================================================
  void _openPaywall({Future Function()? pendingAction}) {
    if (pendingAction != null) {
      _pendingAction = pendingAction;
    }
    if (_livePriceString == null && !_isLoadingOfferings && !kIsWeb) {
      _loadLifetimeOffering();
    }
    setState(() => _showPaywall = true);
  }

  Future<void> _handleProtectedLimitationTap({
    required String title,
    required String description,
    required Future Function()? action,
  }) async {
    if (_isPro || _sessionProConfirmed) {
      if (action != null) {
        await action();
      }
      return;
    }

    if (_livePriceString == null && !_isLoadingOfferings && !kIsWeb) {
      _loadLifetimeOffering();
    }

    HapticFeedback.lightImpact();
    _pendingAction = action;
    await _showUnlockPromptDialog(
      title: title,
      description: description,
      action: action,
    );
  }

  Future<void> _showUnlockPromptDialog({
    required String title,
    required String description,
    required Future Function()? action,
  }) async {
    await showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Unlock Pro',
      barrierColor: const Color(0xB8061015),
      transitionDuration: const Duration(milliseconds: 210),
      pageBuilder: (dialogContext, anim1, anim2) {
        return BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 360),
                child: Material(
                  color: Colors.transparent,
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(24, 26, 24, 18),
                    decoration: BoxDecoration(
                      color: _kCardBg,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: _kBorderSlate),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x99000000),
                          blurRadius: 32,
                          offset: Offset(0, 14),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Center(
                          child: Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: _kBgTop,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: _kBorderSlate),
                            ),
                            child: const Icon(
                              Icons.lock_outline_rounded,
                              color: _kTextPrimary,
                              size: 22,
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        Text(
                          title,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.outfit(
                            color: _kTextPrimary,
                            fontSize: 19.5,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.2,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          description,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.outfit(
                            color: _kTextSecondary,
                            fontSize: 13.5,
                            height: 1.45,
                          ),
                        ),
                        const SizedBox(height: 22),
                        SizedBox(
                          height: 48,
                          child: ElevatedButton(
                            onPressed: () {
                              Navigator.of(dialogContext).pop();
                              _openPaywall(pendingAction: action);
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: _kBgTop,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(13),
                              ),
                            ),
                            child: Text(
                              'Unlock Now',
                              style: GoogleFonts.outfit(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextButton(
                          onPressed: () => Navigator.of(dialogContext).pop(),
                          style: TextButton.styleFrom(
                            foregroundColor: _kTextSecondary,
                            padding: const EdgeInsets.symmetric(vertical: 8),
                          ),
                          child: Text(
                            'Not Now',
                            style: GoogleFonts.outfit(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
      transitionBuilder: (ctx, anim, secondaryAnim, child) {
        final CurvedAnimation curved = CurvedAnimation(
          parent: anim,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        );
        return FadeTransition(
          opacity: curved,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.94, end: 1.0).animate(curved),
            child: child,
          ),
        );
      },
    );
  }

  // ===========================================================================
  // ROOT BUILD
  // ===========================================================================
  @override
  Widget build(BuildContext context) {
    return Container(
      width: widget.width ?? double.infinity,
      height: widget.height ?? double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [_kBgTop, _kBgMid, _kBgBottom],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              child: _showPaywall
                  ? KeyedSubtree(
                      key: const ValueKey('instructor_limitations_paywall'),
                      child: _buildPaywallScreen(),
                    )
                  : KeyedSubtree(
                      key: const ValueKey('instructor_limitations_menu'),
                      child: _buildLimitationsMenu(),
                    ),
            ),
          ),
          if (_toastMessage != null)
            Positioned(
              left: 20,
              right: 20,
              top: MediaQuery.of(context).padding.top + 12,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Material(
                    color: Colors.transparent,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 11,
                      ),
                      decoration: BoxDecoration(
                        color: _kCardBg.withAlpha(245),
                        borderRadius: BorderRadius.circular(13),
                        border: Border.all(
                          color: _toastAccent.withAlpha(115),
                        ),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x66000000),
                            blurRadius: 18,
                            offset: Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(_toastIcon, color: _toastAccent, size: 18),
                          const SizedBox(width: 10),
                          Flexible(
                            child: Text(
                              _toastMessage!,
                              style: GoogleFonts.outfit(
                                color: _kTextPrimary,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  // ===========================================================================
  // ORIGINAL LIMITATIONS MENU UI (EXACT DESIGN PRESERVED)
  // ===========================================================================
  Widget _buildLimitationsMenu() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 60.0, bottom: 20.0),
          child: Column(
            children: [
              Text(
                'A320 LIMITATIONS',
                style: GoogleFonts.outfit(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 5),
              Container(width: 60, height: 3, color: _kAccentBlue),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 40),
            children: [
              _buildBtn(
                'SPEEDS',
                Icons.speed,
                'Unlock VMO/MMO, VFE, VLE/VLO, tire, wiper, and turbulence penetration speed limits.',
                widget.onSpeedsTap,
              ),
              _buildBtn(
                'PRESSURIZATION',
                Icons.compress,
                'Unlock cabin differential pressure margins, safety valve settings, and altitude limits.',
                widget.onPressTap,
              ),
              _buildBtn(
                'AIR CONDITIONING',
                Icons.air,
                'Unlock pack operating limits, LP ground air supply rules, and bleed air restrictions.',
                widget.onAirTap,
              ),
              _buildBtn(
                'FUEL',
                Icons.local_gas_station,
                'Unlock fuel temperature limits, wing tank imbalance margins, and minimum takeoff fuel.',
                widget.onFuelTap,
              ),
              _buildBtn(
                'HYDRAULIC',
                Icons.settings_input_component,
                'Unlock hydraulic operating pressures, RAT limits, and PTU operational criteria.',
                widget.onHydTap,
              ),
              _buildBtn(
                'ELECTRICAL SYSTEM',
                Icons.flash_on,
                'Unlock IDG, APU generator, TR load limits, and minimum battery voltage requirements.',
                widget.onElecTap,
              ),
              _buildBtn(
                'WEIGHT AND BALANCE',
                Icons.monitor_weight,
                'Unlock MTOW, MLW, MZFW, taxi weights, and certified center of gravity envelopes.',
                widget.onWeightTap,
              ),
              _buildBtn(
                'AUTO PILOT & FMGS',
                Icons.auto_mode,
                'Unlock minimum AP engagement heights, approach modes, and FMGS operating limits.',
                widget.onAutopilotTap,
              ),
              _buildBtn(
                'AUTO LAND',
                Icons.flight_land,
                'Unlock autoland wind limitations, glideslope angles, and CAT II/III criteria.',
                widget.onAutolandTap,
              ),
              _buildBtn(
                'FLIGHT CONTROLS',
                Icons.gamepad,
                'Unlock load factor envelopes, flap/slat operating rules, and control law limits.',
                widget.onControlsTap,
              ),
              _buildBtn(
                'APU',
                Icons.power,
                'Unlock APU starter cycles, maximum EGT, and electrical/bleed altitude envelopes.',
                widget.onApuTap,
              ),
              _buildBtn(
                'NAVIGATION',
                Icons.explore,
                'Unlock ADIRS, GPS/RNAV, RNP, and standby instrument navigation limitations.',
                widget.onNavTap,
              ),
              _buildBtn(
                'OXYGEN',
                Icons.air_rounded,
                'Unlock minimum flight crew oxygen pressures and dispatch regulatory requirements.',
                widget.onOxygenTap,
              ),
              _buildBtn(
                'BRAKES & STEERING',
                Icons.directions_car,
                'Unlock brake temperature limits, cooling rules, and nosewheel steering angles.',
                widget.onBrakesTap,
              ),
              _buildBtn(
                'POWER PLANT',
                Icons.settings_suggest,
                'Unlock engine EGT limits, N1/N2 maximums, oil margins, and starter duty cycles.',
                widget.onPowerTap,
              ),
              _buildBtn(
                'AIRPORT OPERATIONS',
                Icons.local_airport,
                'Unlock runway slope, elevation, contaminated runway, and wind limits.',
                widget.onAirportTap,
              ),
              _buildBtn(
                'OPERATIONS',
                Icons.assignment,
                'Unlock operational dispatch limitations, icing criteria, and general flight limits.',
                widget.onOpsTap,
              ),
              if (!_isPro) ...[
                const SizedBox(height: 12),
                Center(
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: _isRestoring ? null : _handleRestorePurchases,
                      borderRadius: BorderRadius.circular(10),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.restore_rounded,
                              size: 15,
                              color: Colors.white60,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              _isRestoring
                                  ? 'Restoring...'
                                  : 'Restore Purchases',
                              style: GoogleFonts.outfit(
                                color: Colors.white60,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBtn(
    String title,
    IconData icon,
    String lockDescription,
    Future Function()? action,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _handleProtectedLimitationTap(
            title: title,
            description: lockDescription,
            action: action,
          ),
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
            decoration: BoxDecoration(
              color: _kCardBg.withAlpha(230),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: _kAccentBlue.withAlpha(102),
                width: 1.5,
              ),
            ),
            child: Row(
              children: [
                Icon(icon, color: _kAccentBlue, size: 24),
                const SizedBox(width: 15),
                Expanded(
                  child: Text(
                    title,
                    style: GoogleFonts.outfit(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const Icon(
                  Icons.arrow_forward_ios_rounded,
                  color: Colors.white24,
                  size: 14,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ===========================================================================
  // CLEAN MINIMALIST PAYWALL SCREEN (WITH PRIVACY, TERMS & CONTACT US)
  // ===========================================================================
  Widget _buildPaywallScreen() {
    return SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final bool isTablet = constraints.maxWidth >= 650;
          return CustomScrollView(
            physics: const ClampingScrollPhysics(),
            slivers: [
              SliverFillRemaining(
                hasScrollBody: false,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    isTablet ? 36 : 24,
                    12,
                    isTablet ? 36 : 24,
                    20,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 440),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Close Button
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  onTap: () =>
                                      setState(() => _showPaywall = false),
                                  borderRadius: BorderRadius.circular(20),
                                  child: Container(
                                    width: 34,
                                    height: 34,
                                    decoration: BoxDecoration(
                                      color: _kCardBg,
                                      shape: BoxShape.circle,
                                      border: Border.all(color: _kBorderSlate),
                                    ),
                                    child: const Icon(
                                      Icons.close_rounded,
                                      color: _kTextSecondary,
                                      size: 18,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const Spacer(flex: 2),

                          // App Mark & Clean Headline
                          Center(
                            child: Container(
                              width: 56,
                              height: 56,
                              decoration: BoxDecoration(
                                color: _kCardBg,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: _kBorderSlate),
                              ),
                              child: const Icon(
                                Icons.flight_takeoff_rounded,
                                color: _kAccentBlue,
                                size: 26,
                              ),
                            ),
                          ),
                          const SizedBox(height: 22),
                          Text(
                            'A320 Instructor Pro',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.outfit(
                              color: _kTextPrimary,
                              fontSize: 28,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.4,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Pay once. Own it forever.',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.outfit(
                              color: _kTextSecondary,
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                            ),
                          ),

                          const SizedBox(height: 30),

                          // Exact Same 5 Features
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            child: Column(
                              children: [
                                _buildPaywallFeatureLine(
                                  'Full ECAM Handling & failure management flows',
                                ),
                                const SizedBox(height: 14),
                                _buildPaywallFeatureLine(
                                  'Complete A320 Training Exams & practice bank',
                                ),
                                const SizedBox(height: 14),
                                _buildPaywallFeatureLine(
                                  'Operations & Systems Limitations quick access',
                                ),
                                const SizedBox(height: 14),
                                _buildPaywallFeatureLine(
                                  'Emergency & Abnormal Memory Items drills',
                                ),
                                const SizedBox(height: 14),
                                _buildPaywallFeatureLine(
                                  'One-time payment — all future updates free',
                                ),
                              ],
                            ),
                          ),

                          const Spacer(flex: 3),
                          const SizedBox(height: 26),

                          // Clean Lifetime Price Strip
                          InkWell(
                            onTap: (_livePriceString == null &&
                                    !_isLoadingOfferings &&
                                    !kIsWeb)
                                ? _loadLifetimeOffering
                                : null,
                            borderRadius: BorderRadius.circular(16),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 18,
                                vertical: 16,
                              ),
                              decoration: BoxDecoration(
                                color: _kCardBg,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: _kBorderSlate),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Lifetime Access',
                                          style: GoogleFonts.outfit(
                                            color: _kTextPrimary,
                                            fontSize: 16,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        const SizedBox(height: 3),
                                        Text(
                                          'One-time purchase • No subscription',
                                          style: GoogleFonts.outfit(
                                            color: _kTextSecondary,
                                            fontSize: 12,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  if (_isLoadingOfferings)
                                    const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        valueColor:
                                            AlwaysStoppedAnimation<Color>(
                                          _kTextSecondary,
                                        ),
                                      ),
                                    )
                                  else if (_livePriceString != null)
                                    Text(
                                      _livePriceString!,
                                      style: GoogleFonts.outfit(
                                        color: _kTextPrimary,
                                        fontSize: 20,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    )
                                  else
                                    Text(
                                      'Once',
                                      style: GoogleFonts.outfit(
                                        color: _kTextSecondary,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),

                          const SizedBox(height: 14),

                          // Crisp Pure-White Primary CTA Button
                          SizedBox(
                            height: 54,
                            child: ElevatedButton(
                              onPressed: _isPurchasing
                                  ? null
                                  : _handlePurchaseLifetime,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.white,
                                disabledBackgroundColor:
                                    const Color(0xCCFFFFFF),
                                foregroundColor: _kBgTop,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(15),
                                ),
                              ),
                              child: _isPurchasing
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.2,
                                        valueColor:
                                            AlwaysStoppedAnimation<Color>(
                                          _kBgTop,
                                        ),
                                      ),
                                    )
                                  : Text(
                                      _livePriceString != null
                                          ? 'Unlock Lifetime • $_livePriceString'
                                          : 'Unlock Lifetime',
                                      style: GoogleFonts.outfit(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                            ),
                          ),

                          const SizedBox(height: 18),

                          // Footer Links: Restore Purchases | Privacy Policy | Terms of Use | Contact Us
                          Wrap(
                            alignment: WrapAlignment.center,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: 2,
                            runSpacing: 4,
                            children: [
                              if (!_isPro) ...[
                                _buildPaywallFooterAction(
                                  label: _isRestoring
                                      ? 'Restoring...'
                                      : 'Restore Purchases',
                                  onTap: _isRestoring
                                      ? () {}
                                      : _handleRestorePurchases,
                                ),
                                _buildPaywallDot(),
                              ],
                              _buildPaywallFooterAction(
                                label: 'Privacy Policy',
                                onTap: () async {
                                  await widget.onPrivacyPolicyTap?.call();
                                },
                              ),
                              _buildPaywallDot(),
                              _buildPaywallFooterAction(
                                label: 'Terms of Use',
                                onTap: () async {
                                  await widget.onTermsOfUseTap?.call();
                                },
                              ),
                              _buildPaywallDot(),
                              _buildPaywallFooterAction(
                                label: 'Contact Us',
                                onTap: () async {
                                  await widget.onContactUsTap?.call();
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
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

  Widget _buildPaywallFeatureLine(String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 22,
          height: 22,
          decoration: BoxDecoration(
            color: _kCardBg,
            shape: BoxShape.circle,
            border: Border.all(color: _kBorderSlate),
          ),
          child: const Icon(
            Icons.check_rounded,
            color: _kAccentBlue,
            size: 13,
          ),
        ),
        const SizedBox(width: 13),
        Expanded(
          child: Text(
            text,
            style: GoogleFonts.outfit(
              color: _kTextPrimary,
              fontSize: 14.5,
              fontWeight: FontWeight.w500,
              height: 1.3,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPaywallFooterAction({
    required String label,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(6),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
          child: Text(
            label,
            style: GoogleFonts.outfit(
              color: _kTextSecondary,
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPaywallDot() {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 2),
      child: Text(
        '•',
        style: TextStyle(
          color: _kBorderSlate,
          fontSize: 13,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
