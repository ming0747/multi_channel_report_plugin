import 'package:flutter_test/flutter_test.dart';
import 'package:multi_channel_report_plugin/multi_channel_report_plugin.dart';
import 'package:multi_channel_report_plugin/src/channel_util.dart'
    show ChannelInfo;

void main() {
  test('Android 未指定渠道时只有上报使用兜底值', () {
    const info = ChannelInfo('android', null);
    expect(info.buildName, 'default');
    expect(info.channelName, 'default');
    expect(info.channel, ChannelType.none);
    expect(info.reportName('toutiao'), 'toutiao');
    expect(info.reportName('custom'), 'custom');
    expect(info.reportName(null), 'default');
  });

  test('iOS 实际渠道固定为 appStore，保留请求头使用的 buildName', () {
    for (final value in [null, 'test']) {
      final info = ChannelInfo('ios', value);
      expect(info.buildName, value ?? 'default');
      expect(info.channelName, 'appStore');
      expect(info.channel, ChannelType.appStore);
      expect(info.reportName('toutiao'), 'appStore');
    }
  });

  test('鸿蒙默认渠道使用 harmonyOS，允许打包覆盖', () {
    const info = ChannelInfo('ohos', null);
    expect(info.isHarmonyOS, isTrue);
    expect(info.buildName, 'harmonyOS');
    expect(info.channel, ChannelType.harmonyOs);
    expect(info.reportName('toutiao'), 'harmonyOS');
    const custom = ChannelInfo('ohos', 'toutiao');
    expect(custom.isHarmonyOS, isTrue);
    expect(custom.channel, ChannelType.toutiao);
    expect(custom.reportName('custom'), 'toutiao');
    expect(const ChannelInfo('android', 'huawei').isHarmonyOS, isFalse);
  });

  test('所有已知渠道的字符串均可映射到对应枚举', () {
    for (final type in ChannelType.values) {
      final info = ChannelInfo('android', type.value);
      expect(info.channel, type);
      expect(
        info.reportName('fallback'),
        type == ChannelType.none ? 'fallback' : type.value,
      );
    }
  });

  test('未知或空渠道保留原始值，允许单独设置上报兜底', () {
    for (final value in ['partner', '', 'default']) {
      final info = ChannelInfo('android', value);
      expect(info.channelName, value);
      expect(info.channel, ChannelType.none);
      expect(info.reportName('toutiao'), 'toutiao');
      expect(info.reportName(null), value);
    }
  });

  test('无需初始化即可读取 CHANNEL，并兼容 ChannelType 和 ReportUtil', () {
    expect(
      ChannelUtil.buildName,
      const String.fromEnvironment('CHANNEL', defaultValue: 'default'),
    );
    expect(ChannelType.buildName, ChannelUtil.buildName);
    expect(ChannelType.isHarmonyOS, ChannelUtil.isHarmonyOS);
    expect(ReportUtil.isHarmonyOS, ChannelUtil.isHarmonyOS);
    expect(
      ChannelUtil.reportName(),
      ChannelUtil.channel == ChannelType.none
          ? 'toutiao'
          : ChannelUtil.channelName,
    );
  });

  const urls = ['https://example.com/event', 'https://example.com/report'];
  Future<void> configure({String? manual, String? fallback = 'toutiao'}) =>
      ReportUtil.setParams(
        ztReportBaseUrl: urls.first,
        myReportBaseUrl: urls.last,
        appid: 'test',
        versionName: '1.0.0',
        channelName: manual,
        fallbackChannelName: fallback,
      );

  void expectBothRoutes(String expected) {
    for (final url in urls) {
      for (final event in ReportEvent.values) {
        final query = Uri.parse(
          ReportUtil.reportUrl(event, url),
        ).queryParameters;
        expect(query['app_name'], expected);
        expect(query['event_name'], event.name);
      }
    }
  }

  test('手动指定渠道优先，下一次省略参数恢复自动识别', () async {
    final original = ChannelUtil.channelName;
    await configure(manual: 'harmony', fallback: 'other');
    expectBothRoutes('harmony');
    expect(ChannelUtil.channelName, original);
    await ReportUtil.setParams(
      ztReportBaseUrl: urls.first,
      myReportBaseUrl: urls.last,
      appid: 'test',
      versionName: '1.0.0',
    );
    expectBothRoutes(ChannelUtil.reportName());
  });

  test('自定义兜底和关闭兜底均适用于两路上报', () async {
    await configure(fallback: 'custom');
    expectBothRoutes(
      ChannelUtil.channel == ChannelType.none
          ? 'custom'
          : ChannelUtil.channelName,
    );
    await configure(fallback: null);
    expectBothRoutes(ChannelUtil.channelName);
  });
}
