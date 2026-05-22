import { router } from '@kit.ArkUI';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { BusinessError } from '@kit.BasicServicesKit';

const TAG = 'SettingsLocationPage';

@Entry
@Component
struct SettingsLocationPage {
  @State private locationServiceSummary: string = 'Native API';
  @State private locationAccessSummary: string =
    'Allowed. You can add your current location as a location.';
  @State private locationAccessBackgroundSummary: string =
    'Please enable “Allow all the time” to have background refreshes for your current location.';
  @State private gpsUsageSummary: string =
    'Enabled. Device’s network provider will be used in priority and most of the time, but GPS can also be used as a fallback.';
  @State private apiKeySummary: string = 'Default (unchanged)';

  private onBackClick(): void {
    router.back();
  }

  private onAboutClick(): void {
    router.pushUrl({ url: 'pages/AboutDefaultPage' })
      .catch((err: BusinessError) =>
        hilog.error(0x0000, TAG, `nav About failed: ${err.message}`));
  }

  private onLocationServiceClick(): void {
    hilog.info(0x0000, TAG, 'Location service row tapped (no navigation edge in graph)');
  }

  private onLocationAccessClick(): void {
    hilog.info(0x0000, TAG, 'Location access row tapped (no navigation edge in graph)');
  }

  private onLocationAccessBackgroundClick(): void {
    hilog.info(0x0000, TAG, 'Location access in background row tapped (no navigation edge in graph)');
  }

  private onGpsUsageClick(): void {
    hilog.info(0x0000, TAG, 'Device’s GPS usage row tapped (no navigation edge in graph)');
  }

  private onApiKeyClick(): void {
    hilog.info(0x0000, TAG, 'API key row tapped (no navigation edge in graph)');
  }

  build() {
    Column() {
      this.TopBar();
      Scroll() {
        Column() {
          Text('General')
            .fontSize(14)
            .fontColor($r('app.color.md_theme_primary'))
            .fontWeight(FontWeight.Medium)
            .width('100%')
            .padding({ left: 16, top: 16, bottom: 8 });

          Column() {
            SettingsLocationRow({
              label: 'Location service',
              summary: this.locationServiceSummary,
              rowId: 'row_location_service',
              onTap: () => this.onLocationServiceClick(),
            });
          }
          .backgroundColor($r('app.color.md_theme_surfaceVariant'))
          .borderRadius(16)
          .margin({ left: 16, right: 16, bottom: 16 })
          .width('calc(100% - 32vp)');

          Text('Native API')
            .fontSize(14)
            .fontColor($r('app.color.md_theme_primary'))
            .fontWeight(FontWeight.Medium)
            .width('100%')
            .padding({ left: 16, top: 8, bottom: 8 });

          Column() {
            SettingsLocationRow({
              label: 'Location access',
              summary: this.locationAccessSummary,
              rowId: 'row_location_access',
              onTap: () => this.onLocationAccessClick(),
            });
            Divider().color($r('app.color.outline')).opacity(0.2).margin({ left: 16, right: 16 });
            SettingsLocationRow({
              label: 'Location access in background',
              summary: this.locationAccessBackgroundSummary,
              rowId: 'row_location_access_background',
              onTap: () => this.onLocationAccessBackgroundClick(),
            });
            Divider().color($r('app.color.outline')).opacity(0.2).margin({ left: 16, right: 16 });
            SettingsLocationRow({
              label: 'Device’s GPS usage',
              summary: this.gpsUsageSummary,
              rowId: 'row_gps_usage',
              onTap: () => this.onGpsUsageClick(),
            });
          }
          .backgroundColor($r('app.color.md_theme_surfaceVariant'))
          .borderRadius(16)
          .margin({ left: 16, right: 16, bottom: 16 })
          .width('calc(100% - 32vp)');

          Text('Baidu IP location (China)')
            .fontSize(14)
            .fontColor($r('app.color.md_theme_primary'))
            .fontWeight(FontWeight.Medium)
            .width('100%')
            .padding({ left: 16, top: 8, bottom: 8 });

          Column() {
            SettingsLocationRow({
              label: 'API key',
              summary: this.apiKeySummary,
              rowId: 'row_api_key',
              onTap: () => this.onApiKeyClick(),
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

      Text('Location')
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
struct SettingsLocationRow {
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
