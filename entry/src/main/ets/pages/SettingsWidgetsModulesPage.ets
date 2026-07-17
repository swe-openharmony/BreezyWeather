import { router } from '@kit.ArkUI';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { BusinessError } from '@kit.BasicServicesKit';

const TAG = 'SettingsWidgetsModulesPage';

@Entry
@Component
struct SettingsWidgetsModulesPage {
  @State private liveWallpaperSummary: string = 'Set a weather animation as wallpaper';
  @State private weekIconModeSummary: string = 'Day / Night';
  @State private monochromeIconsEnabled: boolean = false;
  @State private notificationWidgetEnabled: boolean = false;
  @State private notificationPersistentEnabled: boolean = true;
  @State private notificationStyleSummary: string = 'Daily forecast';
  @State private tempStatusBarIconEnabled: boolean = false;

  private onBackClick(): void {
    router.back();
  }

  private onAboutClick(): void {
    router.pushUrl({ url: 'pages/AboutDefaultPage' })
      .catch((err: BusinessError) => hilog.error(0x0000, TAG, `nav About failed: ${err.message}`));
  }

  private onLiveWallpaperClick(): void {
    hilog.info(0x0000, TAG, 'Live wallpaper row tapped (no outgoing edge in state_graph)');
  }

  private onWeekIconModeClick(): void {
    hilog.info(0x0000, TAG, 'Week icon mode row tapped (no outgoing edge in state_graph)');
  }

  private onMonochromeIconsRowClick(): void {
    this.monochromeIconsEnabled = !this.monochromeIconsEnabled;
  }

  private onMonochromeIconsChange(checked: boolean): void {
    this.monochromeIconsEnabled = checked;
    hilog.info(0x0000, TAG, `monochrome icons: ${checked}`);
  }

  private onNotificationWidgetRowClick(): void {
    this.notificationWidgetEnabled = !this.notificationWidgetEnabled;
  }

  private onNotificationWidgetChange(checked: boolean): void {
    this.notificationWidgetEnabled = checked;
    hilog.info(0x0000, TAG, `notification widget: ${checked}`);
  }

  private onPersistentRowClick(): void {
    this.notificationPersistentEnabled = !this.notificationPersistentEnabled;
  }

  private onPersistentChange(checked: boolean): void {
    this.notificationPersistentEnabled = checked;
    hilog.info(0x0000, TAG, `notification persistent: ${checked}`);
  }

  private onStyleClick(): void {
    hilog.info(0x0000, TAG, 'Notification style row tapped (no outgoing edge in state_graph)');
  }

  private onTempStatusBarRowClick(): void {
    this.tempStatusBarIconEnabled = !this.tempStatusBarIconEnabled;
  }

  private onTempStatusBarChange(checked: boolean): void {
    this.tempStatusBarIconEnabled = checked;
    hilog.info(0x0000, TAG, `temperature status bar icon: ${checked}`);
  }

  @Builder
  TopBar() {
    Row() {
      Button({ type: ButtonType.Circle, stateEffect: true }) {
        Image($r('app.media.ic_toolbar_back'))
          .width(24)
          .height(24)
          .fillColor($r('app.color.md_theme_onSurface'))
      }
      .width(48)
      .height(48)
      .backgroundColor(Color.Transparent)
      .id('action_back')
      .accessibilityText('Back')
      .onClick(() => this.onBackClick())

      Text('External modules')
        .fontSize(20)
        .fontWeight(FontWeight.Medium)
        .fontColor($r('app.color.md_theme_onSurface'))
        .layoutWeight(1)
        .margin({ left: 16 })

      Button({ type: ButtonType.Circle, stateEffect: true }) {
        Image($r('app.media.ic_about'))
          .width(24)
          .height(24)
          .fillColor($r('app.color.md_theme_onSurface'))
      }
      .width(48)
      .height(48)
      .backgroundColor(Color.Transparent)
      .id('action_about')
      .accessibilityText('About')
      .onClick(() => this.onAboutClick())
    }
    .width('100%')
    .height(64)
    .padding({ left: 8, right: 8 })
    .alignItems(VerticalAlign.Center)
    .backgroundColor($r('app.color.md_theme_surface'))
  }

  @Builder
  SectionHeader(label: string) {
    Text(label)
      .fontSize(14)
      .fontWeight(FontWeight.Medium)
      .fontColor($r('app.color.md_theme_primary'))
      .width('100%')
      .padding({ left: 16, right: 16, top: 16, bottom: 8 })
  }

  @Builder
  SummaryRow(rowId: string, label: string, summary: string, onTap: () => void) {
    Column() {
      Text(label)
        .fontSize(16)
        .fontColor($r('app.color.md_theme_onSurface'))
        .width('100%')
        .textAlign(TextAlign.Start)
      Text(summary)
        .fontSize(13)
        .fontColor($r('app.color.md_theme_onSurfaceVariant'))
        .width('100%')
        .textAlign(TextAlign.Start)
        .margin({ top: 4 })
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 14, bottom: 14 })
    .alignItems(HorizontalAlign.Start)
    .backgroundColor($r('app.color.md_theme_surface'))
    .id(rowId)
    .accessibilityText(label)
    .onClick(onTap)
  }

  @Builder
  ToggleRow(rowId: string, label: string, summary: string, isOn: boolean,
            onRowTap: () => void, onToggleChange: (v: boolean) => void) {
    Row() {
      Column() {
        Text(label)
          .fontSize(16)
          .fontColor($r('app.color.md_theme_onSurface'))
          .width('100%')
          .textAlign(TextAlign.Start)
        Text(summary)
          .fontSize(13)
          .fontColor($r('app.color.md_theme_onSurfaceVariant'))
          .width('100%')
          .textAlign(TextAlign.Start)
          .margin({ top: 4 })
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)

      Toggle({ type: ToggleType.Switch, isOn: isOn })
        .selectedColor($r('app.color.md_theme_primary'))
        .margin({ left: 16 })
        .onChange((v: boolean) => onToggleChange(v))
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 14, bottom: 14 })
    .alignItems(VerticalAlign.Center)
    .backgroundColor($r('app.color.md_theme_surface'))
    .id(rowId)
    .accessibilityText(label)
    .onClick(onRowTap)
  }

  build() {
    Column() {
      this.TopBar()
      Scroll() {
        Column() {
          this.SectionHeader('General')

          this.SummaryRow('row_live_wallpaper', 'Live wallpaper',
            this.liveWallpaperSummary, () => this.onLiveWallpaperClick())

          this.SummaryRow('row_week_icon_mode', 'Icon to display in weekly views',
            this.weekIconModeSummary, () => this.onWeekIconModeClick())

          this.ToggleRow('row_monochrome_icons', 'Monochrome icons',
            this.monochromeIconsEnabled ? 'Enabled' : 'Disabled',
            this.monochromeIconsEnabled,
            () => this.onMonochromeIconsRowClick(),
            (v: boolean) => this.onMonochromeIconsChange(v))

          this.SectionHeader('Notification widget')

          this.ToggleRow('row_notification_widget', 'Notification widget',
            this.notificationWidgetEnabled ? 'Enabled' : 'Disabled',
            this.notificationWidgetEnabled,
            () => this.onNotificationWidgetRowClick(),
            (v: boolean) => this.onNotificationWidgetChange(v))

          this.ToggleRow('row_persistent', 'Persistent',
            this.notificationPersistentEnabled ? 'Enabled' : 'Disabled',
            this.notificationPersistentEnabled,
            () => this.onPersistentRowClick(),
            (v: boolean) => this.onPersistentChange(v))

          this.SummaryRow('row_style', 'Style',
            this.notificationStyleSummary, () => this.onStyleClick())

          this.ToggleRow('row_temp_status_bar_icon', 'Temperature as status bar icon',
            this.tempStatusBarIconEnabled ? 'Enabled' : 'Disabled',
            this.tempStatusBarIconEnabled,
            () => this.onTempStatusBarRowClick(),
            (v: boolean) => this.onTempStatusBarChange(v))
        }
        .width('100%')
      }
      .layoutWeight(1)
      .width('100%')
      .scrollBar(BarState.Auto)
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.md_theme_background'))
  }
}
