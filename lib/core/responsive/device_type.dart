import 'package:flutter/widgets.dart';

/// Global device categories used across modules for adaptive rendering.
enum AppDeviceType {
  mobile,
  tablet,
  tv,
  interactiveDisplay,
}

class AppDeviceBreakpoints {
  const AppDeviceBreakpoints._();

  /// Uses logical pixels on shortest side to stay stable across orientation.
  static const double tabletMinShortestSide = 600;
  static const double tvMinShortestSide = 900;
  static const double interactiveMinShortestSide = 1200;
}

class AppDeviceInfo {
  const AppDeviceInfo({
    required this.size,
    required this.orientation,
  });

  final Size size;
  final Orientation orientation;

  double get shortestSide => size.shortestSide;
  double get longestSide => size.longestSide;

  AppDeviceType get type => AppDeviceInfo.typeFromShortestSide(shortestSide);

  bool get isMobile => type == AppDeviceType.mobile;
  bool get isTablet => type == AppDeviceType.tablet;
  bool get isTv => type == AppDeviceType.tv;
  bool get isInteractiveDisplay => type == AppDeviceType.interactiveDisplay;

  static AppDeviceType typeFromShortestSide(double shortestSide) {
    if (shortestSide >= AppDeviceBreakpoints.interactiveMinShortestSide) {
      return AppDeviceType.interactiveDisplay;
    }
    if (shortestSide >= AppDeviceBreakpoints.tvMinShortestSide) {
      return AppDeviceType.tv;
    }
    if (shortestSide >= AppDeviceBreakpoints.tabletMinShortestSide) {
      return AppDeviceType.tablet;
    }
    return AppDeviceType.mobile;
  }

  static AppDeviceInfo of(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    return AppDeviceInfo(
      size: mediaQuery.size,
      orientation: mediaQuery.orientation,
    );
  }

  T when<T>({
    required T mobile,
    required T tablet,
    required T tv,
    required T interactiveDisplay,
  }) {
    switch (type) {
      case AppDeviceType.mobile:
        return mobile;
      case AppDeviceType.tablet:
        return tablet;
      case AppDeviceType.tv:
        return tv;
      case AppDeviceType.interactiveDisplay:
        return interactiveDisplay;
    }
  }
}

extension AppDeviceContextX on BuildContext {
  AppDeviceInfo get deviceInfo => AppDeviceInfo.of(this);

  AppDeviceType get deviceType => deviceInfo.type;

  bool get isMobileDevice => deviceType == AppDeviceType.mobile;
  bool get isTabletDevice => deviceType == AppDeviceType.tablet;
  bool get isTvDevice => deviceType == AppDeviceType.tv;
  bool get isInteractiveDisplayDevice =>
      deviceType == AppDeviceType.interactiveDisplay;
}
