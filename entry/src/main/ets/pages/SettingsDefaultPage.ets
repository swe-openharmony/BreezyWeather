import { router } from '@kit.ArkUI';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { BusinessError } from '@kit.BasicServicesKit';

const TAG = 'SettingsDefaultPage';

interface SettingsCategory {
  id: string;
  title: Resource;
  summary: ResourceStr;
  icon: Resource;
  route: string;
}

@Entry
@Component
struct SettingsDefaultPage {
  @State private categories: SettingsCategory[] = [
    {
      id: 'row_background_updates',
      title: $r('app.string.settings_background_updates'),
      summary: $r('app.string.settings_background_updates_summary'),
      icon: $r('app.media.ic_sync'),
      route: 'pages/SettingsBackgroundUpdatesPage'
    },
    {
      id: 'row_appearance',
      title: $r('app.string.settings_appearance'),
      summary: $r('app.string.settings_appearance_summary'),
      icon: $r('app.media.ic_palette'),
      route: 'pages/SettingsAppearancePage'
    },
    {
      id: 'row_main_screen',
      title: $r('app.string.settings_main'),
      summary: $r('app.string.settings_main_summary'),
      icon: $r('app.media.ic_home'),
      route: 'pages/SettingsMainScreenPage'
    },
    {
      id: 'row_notifications',
      title: $r('app.string.settings_notifications'),
      summary: $r('app.string.settings_notifications_summary'),
      icon: $r('app.media.ic_notifications'),
      route: 'pages/SettingsNotificationsPage'
    },
    {
      id: 'row_external_modules',
      title: $r('app.string.settings_modules'),
      summary: $r('app.string.settings_modules_summary'),
      icon: $r('app.media.ic_widgets'),
      route: 'pages/SettingsWidgetsModulesPage'
    },
    {
      id: 'row_location',
      title: $r('app.string.settings_location'),
      summary: $r('app.string.settings_location_summary'),
      icon: $r('app.media.ic_location'),
      route: 'pages/SettingsLocationPage'
    },
    {
      id: 'row_weather_sources',
      title: $r('app.string.settings_weather_sources'),
      summary: $r('app.string.settings_weather_sources_summary'),
      icon: $r('app.media.ic_cloud'),
      route: 'pages/SettingsWeatherSourcesPage'
    },
    {
      id: 'row_debug',
      title: $r('app.string.settings_debug'),
      summary: $r('app.string.settings_debug_summary'),
      icon: $r('app.media.ic_bug_report'),
      route: 'pages/SettingsDebugPage'
    }
  ];

  private onBackClick(): void {
    router.back();
  }

  private onAboutClick(): void {
    router.pushUrl({ url: 'pages/AboutDefaultPage' })
      .catch((err: BusinessError) => {
        hilog.error(0x0000, TAG, `nav to about failed: ${err.message}`);
      });
  }

  private navigateTo(route: string): void {
    router.pushUrl({ url: route })
      .catch((err: BusinessError) => {
        hilog.error(0x0000, TAG, `nav to ${route} failed: ${err.message}`);
      });
  }

  @Builder
  TopBar() {
    Row() {
      Image($r('app.media.ic_toolbar_back'))
        .width(28)
        .height(28)
        .fillColor($r('app.color.colorTextDark'))
        .id('action_back')
        .accessibilityText('Back')
        .onClick(() => this.onBackClick())

      Text($r('app.string.action_settings'))
        .fontSize(20)
        .fontWeight(FontWeight.Medium)
        .fontColor($r('app.color.colorTextDark'))
        .layoutWeight(1)
        .margin({ left: 24 })

      Image($r('app.media.ic_about'))
        .width(28)
        .height(28)
        .fillColor($r('app.color.colorTextDark'))
        .id('action_about')
        .accessibilityText('About')
        .onClick(() => this.onAboutClick())
    }
    .width('100%')
    .height(64)
    .padding({ left: 16, right: 16 })
    .alignItems(VerticalAlign.Center)
  }

  @Builder
  CategoryRow(item: SettingsCategory) {
    Row() {
      Image(item.icon)
        .width(28)
        .height(28)
        .fillColor($r('app.color.colorTextDark2nd'))
        .margin({ right: 20 })

      Column({ space: 4 }) {
        Text(item.title)
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.colorTextDark'))
          .width('100%')

        Text(item.summary)
          .fontSize(13)
          .fontColor($r('app.color.colorTextDark2nd'))
          .width('100%')
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)
    }
    .width('100%')
    .padding({ left: 20, right: 20, top: 16, bottom: 16 })
    .alignItems(VerticalAlign.Center)
    .id(item.id)
    .accessibilityText(item.title)
    .onClick(() => this.navigateTo(item.route))
  }

  build() {
    Column() {
      this.TopBar()

      List() {
        ForEach(this.categories, (item: SettingsCategory) => {
          ListItem() {
            this.CategoryRow(item)
          }
        }, (item: SettingsCategory) => item.id)
      }
      .layoutWeight(1)
      .width('100%')
      .divider({
        strokeWidth: 0.5,
        color: $r('app.color.colorTextLight2nd'),
        startMargin: 68,
        endMargin: 16
      })
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.background'))
  }
}
