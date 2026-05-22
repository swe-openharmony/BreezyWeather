import { router } from '@kit.ArkUI';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { BusinessError } from '@kit.BasicServicesKit';

const TAG = 'PreviewIconDefaultPage';

interface IconPackEntry {
  id: string;
  name: string;
  iconMedia: Resource;
}

@Entry
@Component
struct PreviewIconDefaultPage {
  @State private iconPacks: IconPackEntry[] = [
    {
      id: 'pack_default',
      name: 'No Name Weather',
      iconMedia: $r('app.media.app_icon')
    }
  ];

  aboutToAppear(): void {
    hilog.info(0x0000, TAG, 'PreviewIconDefaultPage shown');
  }

  private onCheckDetailsClick(packId: string): void {
    hilog.info(0x0000, TAG, `check details: ${packId}`);
  }

  private onCloseClick(): void {
    router.back();
  }

  build() {
    Stack({ alignContent: Alignment.Center }) {
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('#80000000');

      Column() {
        Text('Icon packs')
          .fontSize(22)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.colorTextTitle'))
          .width('100%')
          .textAlign(TextAlign.Start)
          .margin({ bottom: 16 });

        ForEach(this.iconPacks, (pack: IconPackEntry) => {
          this.IconPackRow(pack);
        }, (pack: IconPackEntry) => pack.id);

        Row() {
          Blank().layoutWeight(1);
          Button('Close', { type: ButtonType.Normal })
            .id('btn_close')
            .accessibilityText('Close')
            .backgroundColor(Color.Transparent)
            .fontColor($r('app.color.md_theme_primary'))
            .fontSize(14)
            .fontWeight(FontWeight.Medium)
            .height(40)
            .onClick(() => this.onCloseClick());
        }
        .width('100%')
        .margin({ top: 12 });
      }
      .padding(24)
      .backgroundColor($r('app.color.md_theme_surface'))
      .borderRadius(28)
      .width('86%')
      .alignItems(HorizontalAlign.Start);
    }
    .width('100%')
    .height('100%');
  }

  @Builder
  IconPackRow(pack: IconPackEntry) {
    Row({ space: 16 }) {
      Image(pack.iconMedia)
        .width(48)
        .height(48)
        .borderRadius(24);

      Text(pack.name)
        .id('pack_name')
        .fontSize(16)
        .fontColor($r('app.color.colorTextContent'))
        .layoutWeight(1);

      Button({ type: ButtonType.Circle }) {
        Image($r('app.media.ic_search'))
          .width(20)
          .height(20)
          .fillColor($r('app.color.colorTextContent'));
      }
      .id('btn_check_details')
      .accessibilityText('Check details')
      .backgroundColor(Color.Transparent)
      .width(40)
      .height(40)
      .onClick(() => this.onCheckDetailsClick(pack.id));
    }
    .width('100%')
    .padding({ top: 8, bottom: 8 })
    .alignItems(VerticalAlign.Center);
  }
}
