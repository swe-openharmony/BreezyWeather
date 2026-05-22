import { router } from '@kit.ArkUI';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { BusinessError } from '@kit.BasicServicesKit';

const TAG = 'SettingsMainScreenPage';

interface SubPageRow {
  id: string;
  label: string;
  summary: string;
  route: string;
}

interface ToggleRow {
  id: string;
  label: string;
  summaryEnabled: string;
  initial: boolean;
}

@Entry
@Component
struct SettingsMainScreenPage {
  @State private weatherBackgroundEnabled: boolean = true;
  @State private thresholdLinesEnabled: boolean = true;
  @State private cardsFadeInEnabled: boolean = true;
  @State private otherElementAnimationsEnabled: boolean = true;
  @State private gravitySensorEnabled: boolean = true;

  private displayedDataRows: SubPageRow[] = [
    {
      id: 'row_blocks',
      label: 'Blocks',
      summary: 'Precipitation nowcasting, Daily forecast, Hourly forecast, Precipitation, Wind, Air quality, Pollen, Humidity, UV index, Visibility, Pressure, Sun, Moon',
      route: 'pages/CardDisplayManageDefaultPage'
    },
    {
      id: 'row_daily_trends',
      label: 'Daily trends',
      summary: 'Conditions, Air quality, Wind, UV index, Precipitation, Sunshine, Feels like',
      route: 'pages/DailyTrendDisplayManageDefaultPage'
    },
    {
      id: 'row_hourly_trends',
      label: 'Hourly trends',
      summary: 'Conditions, Air quality, Wind, UV index, Precipitation, Feels like, Humidity / Dew point, Pressure, Cloud cover, Visibility',
      route: 'pages/HourlyTrendDisplayManageDefaultPage'
    }
  ];

  private onSubPageRowClick(route: string): void {
    router.pushUrl({ url: route })
      .catch((err: BusinessError) => {
        hilog.error(0x0000, TAG, 'nav failed: %{public}s', err.message);
      });
  }

  private onBackClick(): void {
    router.back();
  }

  private onAboutClick(): void {
    hilog.warn(0x0000, TAG, 'TODO: navigate to About — no outgoing edge in state_graph');
  }

  build() {
    Column() {
      this.TopBar()
      Scroll() {
        Column({ space: 0 }) {
          this.SectionHeader('Displayed data')
          ForEach(this.displayedDataRows, (row: SubPageRow) => {
            this.SubPageCard(row)
          }, (row: SubPageRow) => row.id)

          this.SectionHeader('Options')
          this.WeatherBackgroundCard()
          this.ThresholdLinesCard()

          this.SectionHeader('Animations')
          this.CardsFadeInCard()
          this.OtherAnimationsCard()
          this.GravitySensorCard()
        }
        .width('100%')
        .padding({ left: 16, right: 16, bottom: 24 })
      }
      .layoutWeight(1)
      .width('100%')
      .align(Alignment.TopStart)
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.md_theme_background'))
  }

  @Builder
  TopBar() {
    Row() {
      Image($r('app.media.ic_toolbar_back'))
        .width(24)
        .height(24)
        .fillColor($r('app.color.md_theme_onBackground'))
        .margin({ left: 12 })
        .id('action_back')
        .accessibilityText('Back')
        .onClick(() => this.onBackClick())

      Column() {
        Text('Main screen')
          .fontSize(24)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.md_theme_onBackground'))
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
      .padding({ left: 16, top: 8, bottom: 8 })

      Image($r('app.media.ic_about'))
        .width(24)
        .height(24)
        .fillColor($r('app.color.md_theme_onBackground'))
        .margin({ right: 12 })
        .id('action_about')
        .accessibilityText('About')
        .onClick(() => this.onAboutClick())
    }
    .width('100%')
    .height(64)
    .padding({ top: 8, bottom: 8 })
    .alignItems(VerticalAlign.Center)
  }

  @Builder
  SectionHeader(title: string) {
    Row() {
      Text(title)
        .fontSize(14)
        .fontWeight(FontWeight.Medium)
        .fontColor($r('app.color.md_theme_primary'))
    }
    .width('100%')
    .padding({ top: 20, bottom: 8, left: 8 })
  }

  @Builder
  SubPageCard(row: SubPageRow) {
    Column() {
      Text(row.label)
        .fontSize(16)
        .fontWeight(FontWeight.Medium)
        .fontColor($r('app.color.md_theme_onSurface'))
        .width('100%')
        .textAlign(TextAlign.Start)

      Text(row.summary)
        .fontSize(13)
        .fontColor($r('app.color.md_theme_onSurfaceVariant'))
        .width('100%')
        .margin({ top: 6 })
        .textAlign(TextAlign.Start)
    }
    .id(row.id)
    .accessibilityText(row.label)
    .width('100%')
    .padding(16)
    .margin({ top: 6, bottom: 6 })
    .backgroundColor($r('app.color.md_theme_surface'))
    .borderRadius(16)
    .onClick(() => this.onSubPageRowClick(row.route))
  }

  @Builder
  WeatherBackgroundCard() {
    Column() {
      Text('Weather-based background')
        .fontSize(16)
        .fontWeight(FontWeight.Medium)
        .fontColor($r('app.color.md_theme_onSurface'))
        .width('100%')
        .textAlign(TextAlign.Start)

      Row() {
        Text(this.weatherBackgroundEnabled ? 'Enabled' : 'Disabled')
          .fontSize(13)
          .fontColor($r('app.color.md_theme_onSurfaceVariant'))
          .layoutWeight(1)
          .textAlign(TextAlign.Start)

        Toggle({ type: ToggleType.Switch, isOn: this.weatherBackgroundEnabled })
          .id('toggle_weather_background')
          .accessibilityText('Weather-based background')
          .onChange((on: boolean) => {
            this.weatherBackgroundEnabled = on;
            hilog.info(0x0000, TAG, 'weatherBackground -> %{public}s', `${on}`);
          })
      }
      .width('100%')
      .margin({ top: 6 })
      .alignItems(VerticalAlign.Center)
    }
    .width('100%')
    .padding(16)
    .margin({ top: 6, bottom: 6 })
    .backgroundColor($r('app.color.md_theme_surface'))
    .borderRadius(16)
  }

  @Builder
  ThresholdLinesCard() {
    Column() {
      Text('Threshold lines on charts')
        .fontSize(16)
        .fontWeight(FontWeight.Medium)
        .fontColor($r('app.color.md_theme_onSurface'))
        .width('100%')
        .textAlign(TextAlign.Start)

      Row() {
        Text(this.thresholdLinesEnabled ? 'Enabled' : 'Disabled')
          .fontSize(13)
          .fontColor($r('app.color.md_theme_onSurfaceVariant'))
          .layoutWeight(1)
          .textAlign(TextAlign.Start)

        Toggle({ type: ToggleType.Switch, isOn: this.thresholdLinesEnabled })
          .id('toggle_threshold_lines')
          .accessibilityText('Threshold lines on charts')
          .onChange((on: boolean) => {
            this.thresholdLinesEnabled = on;
            hilog.info(0x0000, TAG, 'thresholdLines -> %{public}s', `${on}`);
          })
      }
      .width('100%')
      .margin({ top: 6 })
      .alignItems(VerticalAlign.Center)
    }
    .width('100%')
    .padding(16)
    .margin({ top: 6, bottom: 6 })
    .backgroundColor($r('app.color.md_theme_surface'))
    .borderRadius(16)
  }

  @Builder
  CardsFadeInCard() {
    Row() {
      Text($r('app.string.settings_main_cards_fade_in_switch'))
        .fontSize(16)
        .fontWeight(FontWeight.Medium)
        .fontColor($r('app.color.md_theme_onSurface'))
        .layoutWeight(1)
        .textAlign(TextAlign.Start)

      Toggle({ type: ToggleType.Switch, isOn: this.cardsFadeInEnabled })
        .id('toggle_cards_fade_in')
        .accessibilityText('Cards fade-in animation')
        .onChange((on: boolean) => {
          this.cardsFadeInEnabled = on;
          hilog.info(0x0000, TAG, 'cardsFadeIn -> %{public}s', `${on}`);
        })
    }
    .width('100%')
    .padding(16)
    .margin({ top: 6, bottom: 6 })
    .backgroundColor($r('app.color.md_theme_surface'))
    .borderRadius(16)
    .alignItems(VerticalAlign.Center)
  }

  @Builder
  OtherAnimationsCard() {
    Row() {
      Text($r('app.string.settings_main_cards_other_element_animations_switch'))
        .fontSize(16)
        .fontWeight(FontWeight.Medium)
        .fontColor($r('app.color.md_theme_onSurface'))
        .layoutWeight(1)
        .textAlign(TextAlign.Start)

      Toggle({ type: ToggleType.Switch, isOn: this.otherElementAnimationsEnabled })
        .id('toggle_other_element_animations')
        .accessibilityText('Other element animations')
        .onChange((on: boolean) => {
          this.otherElementAnimationsEnabled = on;
          hilog.info(0x0000, TAG, 'otherElementAnimations -> %{public}s', `${on}`);
        })
    }
    .width('100%')
    .padding(16)
    .margin({ top: 6, bottom: 6 })
    .backgroundColor($r('app.color.md_theme_surface'))
    .borderRadius(16)
    .alignItems(VerticalAlign.Center)
  }

  @Builder
  GravitySensorCard() {
    Row() {
      Text($r('app.string.settings_main_gravity_sensor_switch'))
        .fontSize(16)
        .fontWeight(FontWeight.Medium)
        .fontColor($r('app.color.md_theme_onSurface'))
        .layoutWeight(1)
        .textAlign(TextAlign.Start)

      Toggle({ type: ToggleType.Switch, isOn: this.gravitySensorEnabled })
        .id('toggle_gravity_sensor')
        .accessibilityText('Gravity sensor')
        .onChange((on: boolean) => {
          this.gravitySensorEnabled = on;
          hilog.info(0x0000, TAG, 'gravitySensor -> %{public}s', `${on}`);
        })
    }
    .width('100%')
    .padding(16)
    .margin({ top: 6, bottom: 6 })
    .backgroundColor($r('app.color.md_theme_surface'))
    .borderRadius(16)
    .alignItems(VerticalAlign.Center)
  }
}
