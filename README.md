# multi_channel_report_plugin

Android、iOS、鸿蒙渠道识别与双路上报。需 Flutter ≥ 3.38.1、Dart ≥ 3.10，鸿蒙使用 OHOS 版 Flutter。

## 安装

在 `pubspec.yaml` 中添加依赖，运行 `flutter pub get`。

```yaml
dependencies:
  multi_channel_report_plugin:
    git:
      url: https://github.com/ming0747/multi_channel_report_plugin.git
      ref: v1.0.0
```

## 渠道与上报

小米渠道打包示例为 `flutter build apk --dart-define=CHANNEL=xiaomi`。

```dart
import 'package:multi_channel_report_plugin/multi_channel_report_plugin.dart';

// 渠道无需初始化
final name = ChannelUtil.channelName;
final isXiaomi = ChannelUtil.channel == ChannelType.xiaomi;

// 用户同意隐私政策后调用
Future<void> activate(String userId) async {
  await ReportUtil.setParams(
    ztReportBaseUrl: 'https://example.com/attribution',
    myReportBaseUrl: 'https://example.com/report',
    appid: 'your-app-id',
    versionName: '1.0.0',
  );
  await ReportUtil.setUserUniqueId(userUniqueId: userId);
  await ReportUtil.report(ReportEvent.activation);
}
```

注册用 `ReportEvent.register`，支付用 `ReportEvent.pay`。

Android 默认渠道为 `default`，鸿蒙默认为 `harmonyOS`，iOS 固定为 `appStore`。两路上报的 `app_name` 优先使用手动传入的 `channelName`。自动识别时，`default` 和未知渠道按 `toutiao` 上报，可在 `setParams` 中设置 `fallbackChannelName`，传 `null` 保留原值。

Android 需声明 `android.permission.INTERNET`，iOS 需配置 `NSUserTrackingUsageDescription`。
