import { router } from '@kit.ArkUI';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { BusinessError } from '@kit.BasicServicesKit';

const TAG = 'SettingsDebugPage';

@Entry
@Component
struct SettingsDebugPage {
  @State private useNumberFormatter: boolean = true;
  @State private useMeasureFormat: boolean = true;

  private onBackClick(): void {
    router.back();
  }

  private onAboutClick(): void {
    // No outgoing state_graph edge from settings_debug for About; keep as no-op per N3.
    hilog.info(0x0000, TAG, 'About icon tapped on debug page (no graph edge)');
  }

  private onShareCrashLogsClick(): void {
    hilog.info(0x0000, TAG, 'Share crash logs tapped');
  }

  private onForceWeatherUpdateClick(): void {
    hilog.info(0x0000, TAG, 'Force weather update tapped');
  }

  private onNetworkUnavailableClick(): void {
    hilog.info(0x0000, TAG, 'Network unavailable trigger tapped');
  }

  private onRequestTimedOutClick(): void {
    hilog.info(0x0000, TAG, 'Request timed out trigger tapped');
  }

  private onApiKeyMissingClick(): void {
    hilog.info(0x0000, TAG, 'Required API key missing trigger tapped');
  }

  private onNumberFormatterChange(checked: boolean): void {
    this.useNumberFormatter = checked;
    hilog.info(0x0000, TAG, `NumberFormatter toggle: ${checked}`);
  }

  private onMeasureFormatChange(checked: boolean): void {
    this.useMeasureFormat = checked;
    hilog.info(0x0000, TAG, `MeasureFormat toggle: ${checked}`);
  }

  build() {
    Column() {
      this.TopBar();
      Scroll() {
        Column({ space: 12 }) {
          Text('Debug')
            .fontSize(32)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.colorTextTitle'))
            .width('100%')
            .padding({ left: 16, top: 8, bottom: 16 });

          Column() {
            DebugActionRow({
              title: 'Share crash logs',
              summary: 'Saves error logs to a file for sharing with the developers',
              rowId: 'row_share_crash_logs',
              onTap: () => this.onShareCrashLogsClick(),
            });
            Divider().color($r('app.color.outline')).opacity(0.2).margin({ left: 16, right: 16 });
            DebugActionRow({
              title: 'Force weather update',
              summary: 'Execute job for debugging purpose',
              rowId: 'row_force_weather_update',
              onTap: () => this.onForceWeatherUpdateClick(),
            });
          }
          .width('90%')
          .margin({ left: 16, right: 16 })
          .backgroundColor($r('app.color.md_theme_surface'))
          .borderRadius(16)
          .padding({ top: 4, bottom: 4 });

          Text('Unit formatting')
            .fontSize(14)
            .fontColor($r('app.color.md_theme_primary'))
            .fontWeight(FontWeight.Medium)
            .width('100%')
            .padding({ left: 16, top: 16, bottom: 8 });

          Column() {
            DebugToggleRow({
              title: 'Use NumberFormatter when possible',
              summary: 'Enabled',
              rowId: 'row_use_number_formatter',
              checked: this.useNumberFormatter,
              onChange: (c: boolean) => this.onNumberFormatterChange(c),
            });
            Divider().color($r('app.color.outline')).opacity(0.2).margin({ left: 16, right: 16 });
            DebugToggleRow({
              title: 'Use MeasureFormat when possible',
              summary: 'Enabled',
              rowId: 'row_use_measure_format',
              checked: this.useMeasureFormat,
              onChange: (c: boolean) => this.onMeasureFormatChange(c),
            });
          }
          .width('90%')
          .margin({ left: 16, right: 16 })
          .backgroundColor($r('app.color.md_theme_surface'))
          .borderRadius(16)
          .padding({ top: 4, bottom: 4 });

          Text('Trigger refresh errors')
            .fontSize(14)
            .fontColor($r('app.color.md_theme_primary'))
            .fontWeight(FontWeight.Medium)
            .width('100%')
            .padding({ left: 16, top: 16, bottom: 8 });

          Column() {
            DebugActionRow({
              title: 'Network unavailable',
              summary: '',
              rowId: 'row_trigger_network_unavailable',
              onTap: () => this.onNetworkUnavailableClick(),
            });
            Divider().color($r('app.color.outline')).opacity(0.2).margin({ left: 16, right: 16 });
            DebugActionRow({
              title: 'Request timed out',
              summary: '',
              rowId: 'row_trigger_request_timed_out',
              onTap: () => this.onRequestTimedOutClick(),
            });
            Divider().color($r('app.color.outline')).opacity(0.2).margin({ left: 16, right: 16 });
            DebugActionRow({
              title: 'Required API key missing',
              summary: '',
              rowId: 'row_trigger_api_key_missing',
              onTap: () => this.onApiKeyMissingClick(),
            });
          }
          .width('90%')
          .margin({ left: 16, right: 16, bottom: 16 })
          .backgroundColor($r('app.color.md_theme_surface'))
          .borderRadius(16)
          .padding({ top: 4, bottom: 4 });
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start);
      }
      .layoutWeight(1)
      .width('100%')
      .scrollBar(BarState.Auto);
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.md_theme_background'));
  }

  @Builder
  TopBar() {
    Row() {
      Image($r('app.media.ic_toolbar_back'))
        .width(24)
        .height(24)
        .fillColor($r('app.color.colorTextTitle'))
        .id('action_back')
        .accessibilityText('Back')
        .onClick(() => this.onBackClick());

      Blank().layoutWeight(1);

      Image($r('app.media.ic_about'))
        .width(24)
        .height(24)
        .fillColor($r('app.color.colorTextTitle'))
        .id('action_about')
        .accessibilityText('About')
        .onClick(() => this.onAboutClick());
    }
    .width('100%')
    .height(56)
    .padding({ left: 16, right: 16 })
    .alignItems(VerticalAlign.Center);
  }
}

@Component
struct DebugActionRow {
  @Prop title: string;
  @Prop summary: string;
  @Prop rowId: string;
  onTap: () => void = () => {};

  build() {
    Column() {
      Text(this.title)
        .fontSize(16)
        .fontWeight(FontWeight.Medium)
        .fontColor($r('app.color.colorTextTitle'))
        .width('100%');
      if (this.summary.length > 0) {
        Text(this.summary)
          .fontSize(13)
          .fontColor($r('app.color.colorTextSubtitle'))
          .width('100%')
          .margin({ top: 4 });
      }
    }
    .id(this.rowId)
    .accessibilityText(this.title)
    .alignItems(HorizontalAlign.Start)
    .width('100%')
    .padding({ left: 16, right: 16, top: 14, bottom: 14 })
    .onClick(() => this.onTap());
  }
}

@Component
struct DebugToggleRow {
  @Prop title: string;
  @Prop summary: string;
  @Prop rowId: string;
  @Prop checked: boolean;
  onChange: (c: boolean) => void = () => {};

  build() {
    Row() {
      Column() {
        Text(this.title)
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.colorTextTitle'))
          .width('100%');
        if (this.summary.length > 0) {
          Text(this.summary)
            .fontSize(13)
            .fontColor($r('app.color.colorTextSubtitle'))
            .width('100%')
            .margin({ top: 4 });
        }
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1);

      Toggle({ type: ToggleType.Switch, isOn: this.checked })
        .id(`${this.rowId}_switch`)
        .accessibilityText(this.title)
        .onChange((on: boolean) => this.onChange(on));
    }
    .id(this.rowId)
    .accessibilityText(this.title)
    .width('100%')
    .padding({ left: 16, right: 16, top: 14, bottom: 14 })
    .alignItems(VerticalAlign.Center)
    .onClick(() => this.onChange(!this.checked));
  }
}
