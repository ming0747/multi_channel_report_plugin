import 'dart:io';

const defaultReportChannel = 'toutiao';

/// 渠道对外传值请使用 [value]，例如鸿蒙的值为 harmonyOS。
enum ChannelType {
  none('default'),
  huawei('huawei'),
  xiaomi('xiaomi'),
  yyb('yyb'),
  vivo('vivo'),
  oppo('oppo'),
  baidu('baidu'),
  kuaishou('kuaishou'),
  toutiao('toutiao'),
  appStore('appStore'),
  guangdiantong('guangdiantong'),
  harmonyOs('harmonyOS');

  const ChannelType(this.value);
  final String value;

  // 兼容宿主已有的 ChannelType 调用。
  static bool get isHarmonyOS => ChannelUtil.isHarmonyOS;
  static String get buildName => ChannelUtil.buildName;
}

/// 同步读取打包渠道，无需调用 ReportUtil.setParams。
abstract final class ChannelUtil {
  static final _current = ChannelInfo(
    Platform.operatingSystem,
    const bool.hasEnvironment('CHANNEL')
        ? const String.fromEnvironment('CHANNEL')
        : null,
  );

  static bool get isHarmonyOS => _current.isHarmonyOS;
  static String get buildName => _current.buildName;
  static String get channelName => _current.channelName;
  static ChannelType get channel => _current.channel;

  /// 默认或未知渠道仅在归因上报时使用兜底值。传 null 保留实际渠道名。
  static String reportName({String? fallback = defaultReportChannel}) =>
      _current.reportName(fallback);
}

/// 区分打包参数、业务渠道和归因上报值。
class ChannelInfo {
  const ChannelInfo(this.platform, this.definedName);

  final String platform;
  final String? definedName;

  bool get isHarmonyOS => platform == 'ohos';
  String get buildName =>
      definedName ??
      (isHarmonyOS ? ChannelType.harmonyOs.value : ChannelType.none.value);
  String get channelName =>
      platform == 'ios' ? ChannelType.appStore.value : buildName;
  ChannelType get channel => ChannelType.values.firstWhere(
    (type) => type.value == channelName,
    orElse: () => ChannelType.none,
  );

  String reportName(String? fallback) =>
      channel == ChannelType.none ? (fallback ?? channelName) : channelName;
}
