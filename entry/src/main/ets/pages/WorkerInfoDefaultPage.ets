import { router } from '@kit.ArkUI';
import { hilog } from '@kit.PerformanceAnalysisKit';

const TAG = 'WorkerInfoDefaultPage';

interface WorkerSection {
  title: Resource;
  body: string;
}

@Entry
@Component
struct WorkerInfoDefaultPage {
  @State private sections: WorkerSection[] = [
    { title: $r('app.string.settings_background_updates_worker_info_enqueued'), body: '-' },
    { title: $r('app.string.settings_background_updates_worker_info_finished'), body: '-' },
    { title: $r('app.string.settings_background_updates_worker_info_running'), body: '-' }
  ];

  aboutToAppear(): void {
    hilog.info(0x0000, TAG, 'aboutToAppear: rendering static worker diagnostics');
  }

  private onBackClick(): void {
    router.back();
  }

  @Builder
  TopBar() {
    Row() {
      Button({ type: ButtonType.Circle, stateEffect: true }) {
        Image($r('app.media.ic_toolbar_back'))
          .width(24)
          .height(24)
          .fillColor($r('app.color.on_background'))
      }
      .width(48)
      .height(48)
      .backgroundColor(Color.Transparent)
      .accessibilityText('Back')
      .onClick(() => this.onBackClick())

      Text($r('app.string.settings_background_updates_worker_info_title'))
        .fontSize(22)
        .fontWeight(FontWeight.Medium)
        .fontColor($r('app.color.on_background'))
        .margin({ left: 8 })
        .layoutWeight(1)
    }
    .width('100%')
    .height(64)
    .padding({ left: 4, right: 16 })
    .alignItems(VerticalAlign.Center)
  }

  @Builder
  WorkerSectionBlock(title: Resource, body: string) {
    Column({ space: 8 }) {
      Text(title)
        .fontSize(20)
        .fontWeight(FontWeight.Medium)
        .fontColor($r('app.color.on_background'))
        .width('100%')
      Text(body)
        .fontSize(14)
        .fontColor($r('app.color.colorTextGrey'))
        .width('100%')
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
    .padding({ left: 16, right: 16, top: 12, bottom: 12 })
  }

  build() {
    Column() {
      this.TopBar()
      Scroll() {
        Column({ space: 8 }) {
          ForEach(this.sections, (section: WorkerSection, index: number) => {
            this.WorkerSectionBlock(section.title, section.body)
            if (index < this.sections.length - 1) {
              Divider()
                .strokeWidth(1)
                .color($r('app.color.outline'))
                .margin({ left: 16, right: 16 })
            }
          }, (section: WorkerSection, index: number) => `${index}`)
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)
        .padding({ top: 8, bottom: 24 })
      }
      .layoutWeight(1)
      .width('100%')
      .scrollBar(BarState.Auto)
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.background'))
  }
}
