import { router } from '@kit.ArkUI';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { BusinessError } from '@kit.BasicServicesKit';

const TAG = 'SettingsNotificationsPage';

@Entry
@Component
struct SettingsNotificationsPage {
  @State private severeAlertsEnabled: boolean = false;
  @State private precipitationsEnabled: boolean = false;
  @State private todayForecastEnabled: boolean = false;
  @State private tomorrowForecastEnabled: boolean = false;
  @State private todayForecastTime: string = '7:00 AM';
  @State private tomorrowForecastTime: string = '9:00 PM';

  private onBackClick(): void {
    router.back();
  }

  private onAboutClick(): void {
    router.pushUrl({ url: 'pages/AboutDefaultPage' })
      .catch((err: BusinessError) => hilog.error(0x0000, TAG, `nav About failed: ${err.message}`));
  }

  private onSevereAlertsRowClick(): void {
    hilog.info(0x0000, TAG, 'Severe alerts row tapped (background updates disabled)');
  }

  private onPrecipitationsRowClick(): void {
    hilog.info(0x0000, TAG, 'Precipitations row tapped (background updates disabled)');
  }

  private onTodayForecastToggle(checked: boolean): void {
    this.todayForecastEnabled = checked;
    hilog.info(0x0000, TAG, `today forecast: ${checked}`);
  }

  private onTomorrowForecastToggle(checked: boolean): void {
    this.tomorrowForecastEnabled = checked;
    hilog.info(0x0000, TAG, `tomorrow forecast: ${checked}`);
  }

  private onTodayForecastTimeClick(): void {
    hilog.info(0x0000, TAG, 'Today forecast time row tapped');
  }

  private onTomorrowForecastTimeClick(): void {
    hilog.info(0x0000, TAG, 'Tomorrow forecast time row tapped');
  }

  build() {
    Column() {
      this.TopBar();
      Scroll() {
        Column({ space: 8 }) {
          Text('General')
            .fontSize(14)
            .fontColor($r('app.color.md_theme_primary'))
            .fontWeight(FontWeight.Medium)
            .width('100%')
            .padding({ left: 16, top: 16, bottom: 8 });

          Column() {
            DisabledNotificationRow({
              label: 'Notifications of severe weather alerts',
              subtitle: 'Unavailable, enable background updates first',
              rowId: 'row_alerts',
              onTap: () => this.onSevereAlertsRowClick(),
            });
            Divider().color($r('app.color.outline')).opacity(0.2).margin({ left: 16, right: 16 });
            DisabledNotificationRow({
              label: 'Notifications of precipitations',
              subtitle: 'Unavailable, enable background updates first',
              rowId: 'row_precipitations',
              onTap: () => this.onPrecipitationsRowClick(),
            });
          }
          .backgroundColor($r('app.color.md_theme_surface'))
          .borderRadius(12)
          .margin({ left: 16, right: 16 })
          .width('90%');

          Text('Forecast')
            .fontSize(14)
            .fontColor($r('app.color.md_theme_primary'))
            .fontWeight(FontWeight.Medium)
            .width('100%')
            .padding({ left: 16, top: 16, bottom: 8 });

          Column() {
            ForecastToggleRow({
              label: 'Notification for the day’s forecast',
              subtitle: this.todayForecastEnabled ? 'Enabled' : 'Disabled',
              rowId: 'row_today_forecast',
              isOn: this.todayForecastEnabled,
              onCheckedChange: (v: boolean) => this.onTodayForecastToggle(v),
            });
            Divider().color($r('app.color.outline')).opacity(0.2).margin({ left: 16, right: 16 });
            ForecastTimeRow({
              label: 'Notification time for the day’s forecast',
              timeText: this.todayForecastTime,
              rowId: 'row_today_forecast_time',
              isEnabled: this.todayForecastEnabled,
              onTap: () => this.onTodayForecastTimeClick(),
            });
            Divider().color($r('app.color.outline')).opacity(0.2).margin({ left: 16, right: 16 });
            ForecastToggleRow({
              label: 'Notification for next-day forecast',
              subtitle: this.tomorrowForecastEnabled ? 'Enabled' : 'Disabled',
              rowId: 'row_tomorrow_forecast',
              isOn: this.tomorrowForecastEnabled,
              onCheckedChange: (v: boolean) => this.onTomorrowForecastToggle(v),
            });
            Divider().color($r('app.color.outline')).opacity(0.2).margin({ left: 16, right: 16 });
            ForecastTimeRow({
              label: 'Notification time for next-day forecast',
              timeText: this.tomorrowForecastTime,
              rowId: 'row_tomorrow_forecast_time',
              isEnabled: this.tomorrowForecastEnabled,
              onTap: () => this.onTomorrowForecastTimeClick(),
            });
          }
          .backgroundColor($r('app.color.md_theme_surface'))
          .borderRadius(12)
          .margin({ left: 16, right: 16, bottom: 24 })
          .width('90%');
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start);
      }
      .layoutWeight(1)
      .width('100%');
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
        .id('toolbar_back')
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
        .id('toolbar_about')
        .accessibilityText('About')
        .onClick(() => this.onAboutClick());
      }
      .width('100%')
      .height(56)
      .padding({ left: 4, right: 4 })
      .alignItems(VerticalAlign.Center);

      Row() {
        Text('Notifications')
          .fontSize(28)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.md_theme_onBackground'));
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 16, bottom: 16 });
    }
    .width('100%');
  }
}

@Component
struct DisabledNotificationRow {
  @Prop label: string;
  @Prop subtitle: string;
  @Prop rowId: string;
  onTap: () => void = () => {};

  build() {
    Row() {
      Column() {
        Text(this.label)
          .fontSize(16)
          .fontColor($r('app.color.md_theme_onSurface'))
          .opacity(0.6);
        Text(this.subtitle)
          .fontSize(13)
          .fontColor($r('app.color.md_theme_onSurfaceVariant'))
          .opacity(0.6)
          .margin({ top: 4 });
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start);

      Toggle({ type: ToggleType.Switch, isOn: false })
        .enabled(false)
        .opacity(0.5);
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 16, bottom: 16 })
    .id(this.rowId)
    .accessibilityText(this.label)
    .onClick(() => this.onTap());
  }
}

@Component
struct ForecastToggleRow {
  @Prop label: string;
  @Prop subtitle: string;
  @Prop rowId: string;
  @Prop isOn: boolean;
  onCheckedChange: (v: boolean) => void = () => {};

  build() {
    Row() {
      Column() {
        Text(this.label)
          .fontSize(16)
          .fontColor($r('app.color.md_theme_onSurface'));
        Text(this.subtitle)
          .fontSize(13)
          .fontColor($r('app.color.md_theme_onSurfaceVariant'))
          .margin({ top: 4 });
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start);

      Toggle({ type: ToggleType.Switch, isOn: this.isOn })
        .onChange((v: boolean) => this.onCheckedChange(v));
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 16, bottom: 16 })
    .id(this.rowId)
    .accessibilityText(this.label);
  }
}

@Component
struct ForecastTimeRow {
  @Prop label: string;
  @Prop timeText: string;
  @Prop rowId: string;
  @Prop isEnabled: boolean;
  onTap: () => void = () => {};

  build() {
    Column() {
      Text(this.label)
        .fontSize(16)
        .fontColor($r('app.color.md_theme_onSurface'))
        .opacity(this.isEnabled ? 1.0 : 0.5);
      Text(this.timeText)
        .fontSize(13)
        .fontColor($r('app.color.md_theme_onSurfaceVariant'))
        .opacity(this.isEnabled ? 1.0 : 0.5)
        .margin({ top: 4 });
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 16, bottom: 16 })
    .alignItems(HorizontalAlign.Start)
    .id(this.rowId)
    .accessibilityText(this.label)
    .onClick(() => {
      if (this.isEnabled) {
        this.onTap();
      }
    });
  }
}
