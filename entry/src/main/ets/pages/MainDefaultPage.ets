import { router } from '@kit.ArkUI';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { BusinessError } from '@kit.BasicServicesKit';

const TAG = 'MainDefaultPage';

@Entry
@Component
struct MainDefaultPage {

  private onBackClick(): void {
    router.back();
  }

  private onSettingsClick(): void {
    router.pushUrl({ url: 'pages/SettingsDefaultPage' })
      .catch((err: BusinessError) => {
        hilog.error(0x0000, TAG, `nav to settings failed: ${err.message}`);
      });
  }

  private onAddNewLocationClick(): void {
    router.pushUrl({ url: 'pages/SearchDefaultPage' })
      .catch((err: BusinessError) => {
        hilog.error(0x0000, TAG, `nav to search failed: ${err.message}`);
      });
  }

  private onAddCurrentLocationClick(): void {
    router.pushUrl({ url: 'pages/MainChooseWeatherSourcesDialogPage' })
      .catch((err: BusinessError) => {
        hilog.error(0x0000, TAG, `nav to choose weather sources failed: ${err.message}`);
      });
  }

  private onAddDebugLocationClick(): void {
    router.pushUrl({ url: 'pages/MainChooseDebugLocationDialogPage' })
      .catch((err: BusinessError) => {
        hilog.error(0x0000, TAG, `nav to choose debug location failed: ${err.message}`);
      });
  }

  build() {
    Column() {
      // Top bar: Back | Locations | Settings
      Row() {
        Image($r('app.media.ic_toolbar_back'))
          .width(28)
          .height(28)
          .fillColor($r('app.color.colorTextDark'))
          .id('action_back')
          .accessibilityText('Back')
          .onClick(() => this.onBackClick())

        Text($r('app.string.locations'))
          .fontSize(20)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.colorTextDark'))
          .layoutWeight(1)
          .margin({ left: 24 })

        Image($r('app.media.ic_settings'))
          .width(28)
          .height(28)
          .fillColor($r('app.color.colorTextDark'))
          .id('action_settings')
          .accessibilityText('Settings')
          .onClick(() => this.onSettingsClick())
      }
      .width('100%')
      .height(64)
      .padding({ left: 16, right: 16 })
      .alignItems(VerticalAlign.Center)

      // Centered empty-state action group
      Column({ space: 16 }) {
        Button() {
          Text($r('app.string.action_add_new_location'))
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .fontColor($r('app.color.on_primary'))
        }
        .id('action_add_new_location')
        .accessibilityText('Add a new location')
        .type(ButtonType.Capsule)
        .backgroundColor($r('app.color.md_theme_primary'))
        .width(320)
        .height(48)
        .onClick(() => this.onAddNewLocationClick())

        Button() {
          Row({ space: 8 }) {
            Image($r('app.media.ic_location'))
              .width(20)
              .height(20)
              .fillColor($r('app.color.md_theme_primary'))
            Text($r('app.string.action_add_current_location'))
              .fontSize(16)
              .fontWeight(FontWeight.Medium)
              .fontColor($r('app.color.md_theme_primary'))
          }
          .alignItems(VerticalAlign.Center)
        }
        .id('action_add_current_location')
        .accessibilityText('Current location')
        .type(ButtonType.Capsule)
        .backgroundColor(Color.Transparent)
        .borderWidth(1)
        .borderColor($r('app.color.md_theme_primary'))
        .width(320)
        .height(48)
        .onClick(() => this.onAddCurrentLocationClick())

        Button() {
          Row({ space: 8 }) {
            Image($r('app.media.ic_bug_report'))
              .width(20)
              .height(20)
              .fillColor($r('app.color.md_theme_primary'))
            Text($r('app.string.action_add_debug_location'))
              .fontSize(16)
              .fontWeight(FontWeight.Medium)
              .fontColor($r('app.color.md_theme_primary'))
          }
          .alignItems(VerticalAlign.Center)
        }
        .id('action_add_debug_location')
        .accessibilityText('Debug')
        .type(ButtonType.Capsule)
        .backgroundColor(Color.Transparent)
        .borderWidth(1)
        .borderColor($r('app.color.md_theme_primary'))
        .width(320)
        .height(48)
        .onClick(() => this.onAddDebugLocationClick())
      }
      .width('100%')
      .layoutWeight(1)
      .justifyContent(FlexAlign.Center)
      .alignItems(HorizontalAlign.Center)
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.md_theme_background'))
  }
}
