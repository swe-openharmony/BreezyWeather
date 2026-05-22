import { router } from '@kit.ArkUI';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { BusinessError } from '@kit.BasicServicesKit';

const TAG = 'SettingsWeatherSourcesPage';

@Entry
@Component
struct SettingsWeatherSourcesPage {
  @State private defaultSourceSummary: string = 'Automatic';
  @State private accuPortalSummary: string = 'Enterprise';
  @State private accuApiKeySummary: string = 'Default (unchanged)';
  @State private accuDaysSummary: string = '15 days';
  @State private accuHoursSummary: string = '240 hours';
  @State private aemetApiKeySummary: string = 'Default (unchanged)';

  private onBackClick(): void {
    router.back();
  }

  private onAboutClick(): void {
    router.pushUrl({ url: 'pages/AboutDefaultPage' })
      .catch((err: BusinessError) => hilog.error(0x0000, TAG, `nav About failed: ${err.message}`));
  }

  private onDefaultSourceClick(): void {
    hilog.info(0x0000, TAG, 'Default source row tapped (no navigation edge in graph)');
  }

  private onPortalClick(): void {
    hilog.info(0x0000, TAG, 'Portal row tapped (no navigation edge in graph)');
  }

  private onAccuApiKeyClick(): void {
    hilog.info(0x0000, TAG, 'AccuWeather API key row tapped (no navigation edge in graph)');
  }

  private onDaysClick(): void {
    hilog.info(0x0000, TAG, 'Days row tapped (no navigation edge in graph)');
  }

  private onHoursClick(): void {
    hilog.info(0x0000, TAG, 'Hours row tapped (no navigation edge in graph)');
  }

  private onAemetApiKeyClick(): void {
    hilog.info(0x0000, TAG, 'AEMET API key row tapped (no navigation edge in graph)');
  }

  build() {
    Column() {
      this.TopBar();
      Scroll() {
        Column({ space: 8 }) {
          Text($r('app.string.settings_weather_sources_section_general'))
            .fontSize(14)
            .fontColor($r('app.color.md_theme_primary'))
            .fontWeight(FontWeight.Medium)
            .width('100%')
            .padding({ left: 16, top: 16, bottom: 8 });

          Column() {
            SettingsSourceRow({
              label: 'Default source for new locations',
              summary: this.defaultSourceSummary,
              rowId: 'row_default_source',
              onTap: () => this.onDefaultSourceClick(),
            });
          }
          .width('100%')
          .backgroundColor($r('app.color.md_theme_surfaceVariant'))
          .borderRadius(16)
          .margin({ left: 16, right: 16 });

          Text('AccuWeather')
            .fontSize(14)
            .fontColor($r('app.color.md_theme_primary'))
            .fontWeight(FontWeight.Medium)
            .width('100%')
            .padding({ left: 16, top: 16, bottom: 8 });

          Column() {
            SettingsSourceRow({
              label: 'Portal',
              summary: this.accuPortalSummary,
              rowId: 'row_accu_portal',
              onTap: () => this.onPortalClick(),
            });
            Divider().color($r('app.color.outline')).opacity(0.2).margin({ left: 16, right: 16 });
            SettingsSourceRow({
              label: 'API key',
              summary: this.accuApiKeySummary,
              rowId: 'row_accu_api_key',
              onTap: () => this.onAccuApiKeyClick(),
            });
            Divider().color($r('app.color.outline')).opacity(0.2).margin({ left: 16, right: 16 });
            SettingsSourceRow({
              label: 'Days',
              summary: this.accuDaysSummary,
              rowId: 'row_accu_days',
              onTap: () => this.onDaysClick(),
            });
            Divider().color($r('app.color.outline')).opacity(0.2).margin({ left: 16, right: 16 });
            SettingsSourceRow({
              label: 'Hours',
              summary: this.accuHoursSummary,
              rowId: 'row_accu_hours',
              onTap: () => this.onHoursClick(),
            });
          }
          .width('100%')
          .backgroundColor($r('app.color.md_theme_surfaceVariant'))
          .borderRadius(16)
          .margin({ left: 16, right: 16 });

          Text('AEMET (Spain)')
            .fontSize(14)
            .fontColor($r('app.color.md_theme_primary'))
            .fontWeight(FontWeight.Medium)
            .width('100%')
            .padding({ left: 16, top: 16, bottom: 8 });

          Column() {
            SettingsSourceRow({
              label: 'API key',
              summary: this.aemetApiKeySummary,
              rowId: 'row_aemet_api_key',
              onTap: () => this.onAemetApiKeyClick(),
            });
          }
          .width('100%')
          .backgroundColor($r('app.color.md_theme_surfaceVariant'))
          .borderRadius(16)
          .margin({ left: 16, right: 16, bottom: 24 });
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
    Column() {
      Row() {
        Button({ type: ButtonType.Circle, stateEffect: true }) {
          Image($r('app.media.ic_toolbar_back'))
            .width(24)
            .height(24)
            .fillColor($r('app.color.md_theme_onBackground'));
        }
        .width(48)
        .height(48)
        .backgroundColor(Color.Transparent)
        .id('action_back')
        .accessibilityText('Back')
        .onClick(() => this.onBackClick());

        Blank().layoutWeight(1);

        Button({ type: ButtonType.Circle, stateEffect: true }) {
          Image($r('app.media.ic_about'))
            .width(24)
            .height(24)
            .fillColor($r('app.color.md_theme_onBackground'));
        }
        .width(48)
        .height(48)
        .backgroundColor(Color.Transparent)
        .id('action_about')
        .accessibilityText('About')
        .onClick(() => this.onAboutClick());
      }
      .width('100%')
      .height(56)
      .padding({ left: 8, right: 8 })
      .alignItems(VerticalAlign.Center);

      Text($r('app.string.settings_weather_sources'))
        .fontSize(28)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.md_theme_onBackground'))
        .width('100%')
        .padding({ left: 16, right: 16, top: 8, bottom: 16 });
    }
    .width('100%');
  }
}

@Component
struct SettingsSourceRow {
  @Prop label: string;
  @Prop summary: string;
  @Prop rowId: string;
  onTap: () => void = () => {};

  build() {
    Column() {
      Text(this.label)
        .fontSize(16)
        .fontWeight(FontWeight.Medium)
        .fontColor($r('app.color.md_theme_onSurface'))
        .width('100%');
      Text(this.summary)
        .fontSize(13)
        .fontColor($r('app.color.md_theme_onSurfaceVariant'))
        .width('100%')
        .margin({ top: 4 });
    }
    .width('100%')
    .padding({ left: 20, right: 20, top: 16, bottom: 16 })
    .alignItems(HorizontalAlign.Start)
    .id(this.rowId)
    .accessibilityText(this.label)
    .onClick(() => this.onTap());
  }
}
