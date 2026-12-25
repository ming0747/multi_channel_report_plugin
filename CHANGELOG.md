## 1.0.0

- 新增 `ChannelUtil` 和 `ChannelType`，支持读取打包渠道和平台默认渠道。
- `ReportUtil.setParams` 可省略 `channelName`。自动上报时，默认和未知渠道使用 `toutiao`，可通过 `fallbackChannelName` 调整。
- 鸿蒙设备字段独立捕获异常，单个字段读取失败时继续上报。

## 0.0.1

- 提供激活、注册和支付事件的双地址上报。
