import { router } from '@kit.ArkUI';
import { hilog } from '@kit.PerformanceAnalysisKit';

const TAG = 'DailyTrendDisplayManageDefaultPage';

interface TrendTag {
  id: string;
  label: string;
}

@Entry
@Component
struct DailyTrendDisplayManageDefaultPage {
  @State private activeTags: TrendTag[] = [
    { id: 'tag_conditions', label: 'Conditions' },
    { id: 'tag_air_quality', label: 'Air quality' },
    { id: 'tag_wind', label: 'Wind' },
    { id: 'tag_uv_index', label: 'UV index' },
    { id: 'tag_precipitation', label: 'Precipitation' },
    { id: 'tag_sunshine', label: 'Sunshine' },
    { id: 'tag_feels_like', label: 'Feels like' }
  ];

  @State private removedTags: TrendTag[] = [];

  private onBackClick(): void {
    router.back();
  }

  private onSortHandlePress(tagId: string): void {
    hilog.info(0x0000, TAG, 'sort handle pressed: %{public}s', tagId);
  }

  private onDeleteClick(tagId: string): void {
    const idx = this.activeTags.findIndex((t: TrendTag) => t.id === tagId);
    if (idx < 0) {
      return;
    }
    const removed = this.activeTags[idx];
    this.activeTags = this.activeTags.filter((t: TrendTag) => t.id !== tagId);
    this.removedTags = [...this.removedTags, removed];
    hilog.info(0x0000, TAG, 'tag removed: %{public}s', tagId);
  }

  private onRestoreClick(tagId: string): void {
    const idx = this.removedTags.findIndex((t: TrendTag) => t.id === tagId);
    if (idx < 0) {
      return;
    }
    const restored = this.removedTags[idx];
    this.removedTags = this.removedTags.filter((t: TrendTag) => t.id !== tagId);
    this.activeTags = [...this.activeTags, restored];
    hilog.info(0x0000, TAG, 'tag restored: %{public}s', tagId);
  }

  @Builder
  TopBar() {
    Row() {
      Button({ type: ButtonType.Circle, stateEffect: true }) {
        Image($r('app.media.ic_toolbar_back'))
          .width(24)
          .height(24)
          .fillColor($r('app.color.colorTextTitle'))
      }
      .width(40)
      .height(40)
      .backgroundColor(Color.Transparent)
      .id('btn_back')
      .accessibilityText('Back')
      .onClick(() => this.onBackClick())

      Text($r('app.string.settings_main_daily_trends_title'))
        .fontSize(20)
        .fontWeight(FontWeight.Medium)
        .fontColor($r('app.color.colorTextTitle'))
        .margin({ left: 16 })
        .layoutWeight(1)
    }
    .width('100%')
    .height(56)
    .padding({ left: 8, right: 16 })
    .backgroundColor($r('app.color.md_theme_surface'))
  }

  @Builder
  ActiveItemRow(tag: TrendTag) {
    Row() {
      Image($r('app.media.ic_drag'))
        .width(24)
        .height(24)
        .fillColor($r('app.color.colorTextGrey'))
        .id('item_card_display_sortButton')
        .accessibilityText('Tap to drag the list items to sort')
        .onClick(() => this.onSortHandlePress(tag.id))

      Text(tag.label)
        .fontSize(16)
        .fontColor($r('app.color.colorTextTitle'))
        .margin({ left: 16 })
        .layoutWeight(1)

      Image($r('app.media.ic_delete'))
        .width(24)
        .height(24)
        .fillColor($r('app.color.colorTextGrey'))
        .id('item_card_display_deleteBtn')
        .accessibilityText('Delete this item')
        .onClick(() => this.onDeleteClick(tag.id))
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 14, bottom: 14 })
    .id('item_card_display_container')
    .accessibilityText('Tap to drag the list items to sort')
  }

  @Builder
  RemovedItemRow(tag: TrendTag) {
    Row() {
      Text(tag.label)
        .fontSize(16)
        .fontColor($r('app.color.colorTextContent'))
        .layoutWeight(1)

      Text('+')
        .fontSize(20)
        .fontColor($r('app.color.colorTextGrey'))
        .accessibilityText('Add')
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 14, bottom: 14 })
    .onClick(() => this.onRestoreClick(tag.id))
  }

  build() {
    Column() {
      this.TopBar()

      Column() {
        List() {
          ForEach(this.activeTags, (tag: TrendTag) => {
            ListItem() {
              this.ActiveItemRow(tag)
            }
          }, (tag: TrendTag) => tag.id)
        }
        .id('recyclerView')
        .layoutWeight(1)
        .width('100%')
        .divider({
          strokeWidth: 1,
          color: $r('app.color.outline'),
          startMargin: 16,
          endMargin: 16
        })

        if (this.removedTags.length > 0) {
          Divider()
            .strokeWidth(1)
            .color($r('app.color.outline'))
            .margin({ top: 8, bottom: 8 })

          List() {
            ForEach(this.removedTags, (tag: TrendTag) => {
              ListItem() {
                this.RemovedItemRow(tag)
              }
            }, (tag: TrendTag) => tag.id)
          }
          .id('bottomRecyclerView')
          .width('100%')
          .height(160)
        }
      }
      .layoutWeight(1)
      .width('100%')
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.md_theme_background'))
  }
}
