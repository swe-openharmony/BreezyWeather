// ====================================================================
// Page: Index (BreezyWeather L0 Home — Locations management)
// Android baseline: D:/OH-Appforge/_doc_screenshots_v2/breezy-weather/L0_home.png
// Layout contract:
//   - Top app bar: back ← + center title "Locations" + gear ⚙ (right)
//   - Empty content area
//   - Three centered pill buttons:
//       1. "Add a new location" (filled primary)
//       2. "Add current location" (outlined, with crosshair glyph)
//       3. "Add debug location" (outlined, with bug glyph)
// Navigation:
//   - Gear ⚙ tap → CardDisplayManageDefaultPage (main-screen settings)
//   - Add buttons → console.info TODO placeholders
// ====================================================================

import { router } from '@kit.ArkUI';
import { hilog } from '@kit.PerformanceAnalysisKit';

const TAG = 'BreezyIndex';

@Entry
@Component
struct Index {
  aboutToAppear(): void {
    hilog.info(0x0000, TAG, 'BreezyWeather L0 home mounted');
  }

  @Builder
  private TopBar() {
    Row() {
      Text('←').fontSize(22).fontColor('#1F1F1F').width(48).height(48).textAlign(TextAlign.Center)
        .accessibilityText('Back')
        .onClick(() => {
          hilog.info(0x0000, TAG, 'back tapped');
          router.back();
        });
      Text('Locations')
        .fontSize(20)
        .fontWeight(FontWeight.Medium)
        .fontColor('#1F1F1F')
        .layoutWeight(1)
        .textAlign(TextAlign.Center);
      // Use ⛭ (U+26ED) gear-without-hub: renders as monochrome text glyph,
      // matching the flat outlined gear in Android baseline (avoids color emoji).
      Text('⛭').fontSize(24).fontColor('#1F1F1F').width(48).height(48).textAlign(TextAlign.Center)
        .accessibilityText('Settings — main screen layout')
        .onClick(() => {
          hilog.info(0x0000, TAG, 'gear → CardDisplayManageDefaultPage');
          router.pushUrl({ url: 'pages/CardDisplayManageDefaultPage' });
        });
    }
    .width('100%')
    .height(64)
    .alignItems(VerticalAlign.Center)
    .backgroundColor('#EBEAF2');
  }

  @Builder
  private FilledPill(label: string, onTap: () => void) {
    Button({ type: ButtonType.Capsule, stateEffect: true }) {
      Text(label).fontSize(16).fontColor('#FFFFFF');
    }
    .height(48)
    .padding({ left: 32, right: 32 })
    .backgroundColor('#5C6BC0')
    .onClick(onTap);
  }

  @Builder
  private OutlinedPill(glyph: string, label: string, onTap: () => void) {
    Button({ type: ButtonType.Capsule, stateEffect: true }) {
      Row() {
        Text(glyph).fontSize(16).fontColor('#3A4CA8').margin({ right: 8 });
        Text(label).fontSize(16).fontColor('#3A4CA8');
      }
      .alignItems(VerticalAlign.Center);
    }
    .height(48)
    .padding({ left: 24, right: 24 })
    .backgroundColor(Color.Transparent)
    .borderColor('#9AA3C7').borderWidth(1)
    .onClick(onTap);
  }

  build() {
    Column() {
      this.TopBar();

      Column({ space: 16 }) {
        this.FilledPill('Add a new location', () => {
          hilog.info(0x0000, TAG, 'Add new location tapped');
          console.info('TODO: add new location');
        });
        this.OutlinedPill('◎', 'Add current location', () => {
          console.info('TODO: add current location');
        });
        // Use ※ (U+203B) reference mark as monochrome text glyph stand-in for
        // Android's small flat bug icon — avoids the colorful 🪲 emoji that
        // clashes with the muted indigo palette.
        this.OutlinedPill('※', 'Add debug location', () => {
          console.info('TODO: add debug location');
        });
      }
      .width('100%')
      .layoutWeight(1)
      .justifyContent(FlexAlign.Center)
      .alignItems(HorizontalAlign.Center);
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#EBEAF2');
  }
}
