import { router } from '@kit.ArkUI';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { BusinessError } from '@kit.BasicServicesKit';

const TAG = 'SettingsAppearancePage';

@Entry
@Component
struct SettingsAppearancePage {
  @State private languageSummary: string = 'Follow system';
  @State private unitsSummary: string = 'Temperature, precipitation, distance, speed, pressure';
  @State private calendarSummary: string = 'Regional preference (None)';
  @State private darkModeSummary: string = 'Follow system (Light)';
  @State private locationDarkSummary: string = 'Always dark when app is in dark mode';
  @State private iconPackSummary: string = 'No Name Weather';

  private onBackClick(): void {
    router.back();
  }

  private onAboutClick(): void {
    router.pushUrl({ url: 'pages/AboutDefaultPage' })
      .catch((err: BusinessError) => hilog.error(0x0000, TAG, `nav About failed: ${err.message}`));
  }

  private onLanguageClick(): void {
    hilog.info(0x0000, TAG, 'Language row tapped (no navigation edge in graph)');
  }

  private onUnitsClick(): void {
    router.pushUrl({ url: 'pages/SettingsUnitPage' })
      .catch((err: BusinessError) => hilog.error(0x0000, TAG, `nav Units failed: ${err.message}`));
  }

  private onAlternateCalendarClick(): void {
    hilog.info(0x0000, TAG, 'Alternate calendar row tapped (no navigation edge in graph)');
  }

  private onAppDarkModeClick(): void {
    hilog.info(0x0000, TAG, 'App dark mode row tapped (no navigation edge in graph)');
  }

  private onLocationDarkModeClick(): void {
    hilog.info(0x0000, TAG, 'Location-based dark mode row tapped (no navigation edge in graph)');
  }

  private onIconPackClick(): void {
    router.pushUrl({ url: 'pages/PreviewIconDefaultPage' })
      .catch((err: BusinessError) => hilog.error(0x0000, TAG, `nav Icon pack failed: ${err.message}`));
  }

  build() {
    Column() {
      this.TopBar();
      Scroll() {
        Column({ space: 8 }) {
          Text($r('app.string.settings_appearance_section_regional'))
            .fontSize(14)
            .fontColor($r('app.color.md_theme_primary'))
            .fontWeight(FontWeight.Medium)
            .width('100%')
            .padding({ left: 16, top: 16, bottom: 8 });

          Column() {
            SettingsRow({
              label: 'Language',
              summary: this.languageSummary,
              rowId: 'row_language',
              onTap: () => this.onLanguageClick(),
            });
            Divider().color($r('app.color.outline')).opacity(0.2).margin({ left: 16, right: 16 });
            SettingsRow({
              label: 'Units',
              summary: this.unitsSummary,
              rowId: 'row_units',
              onTap: () => this.onUnitsClick(),
            });
            Divider().color($r('app.color.outline')).opacity(0.2).margin({ left: 16, right: 16 });
            SettingsRow({
              label: 'Alternate calendar',
              summary: this.calendarSummary,
              rowId: 'row_alternate_calendar',
              onTap: () => this.onAlternateCalendarClick(),
            });
          }
          .backgroundColor($r('app.color.md_theme_surfaceVariant'))
          .borderRadius(16)
          .margin({ left: 16, right: 16 })
          .width('calc(100% - 32vp)');

          Text($r('app.string.settings_appearance_section_theme'))
            .fontSize(14)
            .fontColor($r('app.color.md_theme_primary'))
            .fontWeight(FontWeight.Medium)
            .width('100%')
            .padding({ left: 16, top: 24, bottom: 8 });

          Column() {
            SettingsRow({
              label: 'App dark mode',
              summary: this.darkModeSummary,
              rowId: 'row_app_dark_mode',
              onTap: () => this.onAppDarkModeClick(),
            });
            Divider().color($r('app.color.outline')).opacity(0.2).margin({ left: 16, right: 16 });
            SettingsRow({
              label: 'Location-based dark mode',
              summary: this.locationDarkSummary,
              rowId: 'row_location_dark_mode',
              onTap: () => this.onLocationDarkModeClick(),
            });
            Divider().color($r('app.color.outline')).opacity(0.2).margin({ left: 16, right: 16 });
            SettingsRow({
              label: 'Icon pack',
              summary: this.iconPackSummary,
              rowId: 'row_icon_pack',
              onTap: () => this.onIconPackClick(),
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

      Text('Appearance')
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
struct SettingsRow {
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
