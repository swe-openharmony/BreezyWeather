import { router } from '@kit.ArkUI';
import { promptAction } from '@kit.ArkUI';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { BusinessError } from '@kit.BasicServicesKit';

const TAG = 'SettingsUnitPage';

interface UnitRow {
  id: string;
  title: Resource;
  summary: string;
}

@Entry
@Component
struct SettingsUnitPage {
  @State private rows: UnitRow[] = [
    {
      id: 'unit_temperature',
      title: $r('app.string.settings_units_temperature'),
      summary: 'Regional preference (degrees Fahrenheit)'
    },
    {
      id: 'unit_precipitation',
      title: $r('app.string.settings_units_precipitation'),
      summary: 'Regional preference (inches)'
    },
    {
      id: 'unit_speed',
      title: $r('app.string.settings_units_speed'),
      summary: 'Regional preference (miles per hour)'
    },
    {
      id: 'unit_distance',
      title: $r('app.string.settings_units_distance'),
      summary: 'Regional preference (miles)'
    },
    {
      id: 'unit_pressure',
      title: $r('app.string.settings_units_pressure'),
      summary: 'Regional preference (inches of mercury)'
    }
  ];

  private onBackClick(): void {
    router.back();
  }

  private onAboutClick(): void {
    hilog.info(0x0000, TAG, 'About menu tapped');
    promptAction.showToast({ message: 'About' });
  }

  private onUnitRowClick(rowId: string): void {
    hilog.info(0x0000, TAG, `unit row tapped: ${rowId}`);
    promptAction.showToast({ message: 'Unit selection dialog' });
  }

  build() {
    Column() {
      this.TopBar();
      Scroll() {
        Column({ space: 8 }) {
          ForEach(this.rows, (row: UnitRow) => {
            this.UnitListItem(row);
          }, (row: UnitRow) => row.id);
        }
        .width('100%')
        .padding({ left: 16, right: 16, top: 8, bottom: 16 });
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
        Button({ type: ButtonType.Circle, stateEffect: true }) {
          Image($r('app.media.ic_toolbar_back'))
            .width(24)
            .height(24)
            .fillColor($r('app.color.md_theme_onSurface'));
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
            .fillColor($r('app.color.md_theme_onSurface'));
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
      .padding({ left: 4, right: 4 })
      .alignItems(VerticalAlign.Center);

      Row() {
        Text($r('app.string.settings_units'))
          .fontSize(28)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.md_theme_onSurface'));
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 8, bottom: 16 })
      .alignItems(VerticalAlign.Center);
    }
    .width('100%');
  }

  @Builder
  UnitListItem(row: UnitRow) {
    Column() {
      Text(row.title)
        .fontSize(16)
        .fontWeight(FontWeight.Medium)
        .fontColor($r('app.color.md_theme_onSurface'))
        .width('100%');
      Text(row.summary)
        .fontSize(13)
        .fontColor($r('app.color.md_theme_onSurfaceVariant'))
        .margin({ top: 4 })
        .width('100%');
    }
    .width('100%')
    .padding({ left: 20, right: 20, top: 18, bottom: 18 })
    .alignItems(HorizontalAlign.Start)
    .backgroundColor($r('app.color.md_theme_surfaceVariant'))
    .borderRadius(16)
    .id(row.id)
    .onClick(() => this.onUnitRowClick(row.id));
  }
}
