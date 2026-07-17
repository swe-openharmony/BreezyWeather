import { router } from '@kit.ArkUI';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { BusinessError } from '@kit.BasicServicesKit';

const TAG = 'SettingsBackgroundUpdatesPage';

@Entry
@Component
struct SettingsBackgroundUpdatesPage {
  @State private refreshRateSummary: string = 'Never';
  @State private skipWhenBatteryLow: boolean = true;

  private onBackClick(): void {
    router.back();
  }

  private onAboutClick(): void {
    hilog.info(0x0000, TAG, 'About icon tapped (no navigation edge in state_graph)');
  }

  private onRefreshRateClick(): void {
    hilog.info(0x0000, TAG, 'Refresh rate row tapped (no navigation edge in state_graph)');
  }

  private onSkipWhenBatteryLowChange(checked: boolean): void {
    this.skipWhenBatteryLow = checked;
    hilog.info(0x0000, TAG, `Skip when battery is low: ${checked}`);
  }

  private onDisableBatteryOptimizationClick(): void {
    hilog.info(0x0000, TAG, 'Disable battery optimization row tapped (no navigation edge in state_graph)');
  }

  private onManufacturerInstructionsClick(): void {
    hilog.info(0x0000, TAG, 'Manufacturer specific instructions row tapped (no navigation edge in state_graph)');
  }

  private onWorkerInfoClick(): void {
    router.pushUrl({ url: 'pages/WorkerInfoDefaultPage' })
      .catch((err: BusinessError) => hilog.error(0x0000, TAG, `nav Worker info failed: ${err.message}`));
  }

  build() {
    Column() {
      this.TopBar();
      Scroll() {
        Column({ space: 8 }) {
          Text($r('app.string.settings_background_updates_section_general'))
            .fontSize(14)
            .fontColor($r('app.color.md_theme_primary'))
            .fontWeight(FontWeight.Medium)
            .width('100%')
            .padding({ left: 16, top: 16, bottom: 8 });

          Column() {
            SummaryRow({
              label: 'Refresh rate',
              summary: this.refreshRateSummary,
              rowId: 'row_refresh_rate',
              onTap: (): void => this.onRefreshRateClick(),
            });
            Divider().color($r('app.color.outline')).opacity(0.2).margin({ left: 16, right: 16 });
            ToggleRow({
              label: 'Skip when battery is low',
              summary: this.skipWhenBatteryLow ? 'Enabled' : 'Disabled',
              rowId: 'row_skip_when_battery_low',
              isOn: this.skipWhenBatteryLow,
              onChange: (checked: boolean): void => this.onSkipWhenBatteryLowChange(checked),
            });
          }
          .backgroundColor($r('app.color.md_theme_surfaceVariant'))
          .borderRadius(16)
          .margin({ left: 16, right: 16 })
          .width('calc(100% - 32vp)');

          Text($r('app.string.settings_background_updates_section_troubleshoot'))
            .fontSize(14)
            .fontColor($r('app.color.md_theme_primary'))
            .fontWeight(FontWeight.Medium)
            .width('100%')
            .padding({ left: 16, top: 24, bottom: 8 });

          Column() {
            SummaryRow({
              label: 'Disable battery optimization',
              summary: 'This is the first thing to try when you don’t receive notifications or widgets are not refreshing.',
              rowId: 'row_disable_battery_optimization',
              onTap: (): void => this.onDisableBatteryOptimizationClick(),
            });
            Divider().color($r('app.color.outline')).opacity(0.2).margin({ left: 16, right: 16 });
            SummaryRow({
              label: 'Manufacturer specific instructions',
              summary: 'Some manufacturers have additional app restrictions that kill background services. The Don’t kill my app! website has info on how to fix it.',
              rowId: 'row_manufacturer_specific_instructions',
              onTap: (): void => this.onManufacturerInstructionsClick(),
            });
            Divider().color($r('app.color.outline')).opacity(0.2).margin({ left: 16, right: 16 });
            SummaryRow({
              label: 'Worker info',
              summary: '',
              rowId: 'row_worker_info',
              onTap: (): void => this.onWorkerInfoClick(),
            });
          }
          .backgroundColor($r('app.color.md_theme_surfaceVariant'))
          .borderRadius(16)
          .margin({ left: 16, right: 16, bottom: 24 })
          .width('calc(100% - 32vp)');
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start);
      }
      .layoutWeight(1)
      .width('100%')
      .align(Alignment.TopStart);
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.md_theme_background'));
  }

  @Builder
  TopBar() {
    Column() {
      Row() {
        Image($r('app.media.ic_toolbar_back'))
          .width(24)
          .height(24)
          .fillColor($r('app.color.md_theme_onSurface'))
          .id('btn_back')
          .accessibilityText('Back')
          .onClick(() => this.onBackClick());
        Blank().layoutWeight(1);
        Image($r('app.media.ic_about'))
          .width(24)
          .height(24)
          .fillColor($r('app.color.md_theme_onSurface'))
          .id('btn_about')
          .accessibilityText('About')
          .onClick(() => this.onAboutClick());
      }
      .width('100%')
      .height(56)
      .padding({ left: 16, right: 16 });

      Text('Background updates')
        .fontSize(28)
        .fontWeight(FontWeight.Medium)
        .fontColor($r('app.color.md_theme_onSurface'))
        .width('100%')
        .padding({ left: 16, top: 8, bottom: 16 });
    }
    .width('100%')
    .backgroundColor($r('app.color.md_theme_background'));
  }
}

@Component
struct SummaryRow {
  @Prop label: string;
  @Prop summary: string;
  @Prop rowId: string;
  onTap: () => void = () => {};

  build() {
    Column() {
      Text(this.label)
        .fontSize(16)
        .fontColor($r('app.color.md_theme_onSurface'))
        .fontWeight(FontWeight.Medium)
        .width('100%');
      if (this.summary.length > 0) {
        Text(this.summary)
          .fontSize(13)
          .fontColor($r('app.color.md_theme_onSurfaceVariant'))
          .margin({ top: 4 })
          .width('100%');
      }
    }
    .alignItems(HorizontalAlign.Start)
    .width('100%')
    .padding({ left: 16, right: 16, top: 16, bottom: 16 })
    .id(this.rowId)
    .accessibilityText(this.label)
    .onClick(() => this.onTap());
  }
}

@Component
struct ToggleRow {
  @Prop label: string;
  @Prop summary: string;
  @Prop rowId: string;
  @Prop isOn: boolean;
  onChange: (checked: boolean) => void = () => {};

  build() {
    Row() {
      Column() {
        Text(this.label)
          .fontSize(16)
          .fontColor($r('app.color.md_theme_onSurface'))
          .fontWeight(FontWeight.Medium)
          .width('100%');
        if (this.summary.length > 0) {
          Text(this.summary)
            .fontSize(13)
            .fontColor($r('app.color.md_theme_onSurfaceVariant'))
            .margin({ top: 4 })
            .width('100%');
        }
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1);

      Toggle({ type: ToggleType.Switch, isOn: this.isOn })
        .onChange((checked: boolean) => this.onChange(checked))
        .id(`${this.rowId}_switch`)
        .accessibilityText(`${this.label} toggle`);
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 16, bottom: 16 })
    .id(this.rowId)
    .accessibilityText(this.label);
  }
}
