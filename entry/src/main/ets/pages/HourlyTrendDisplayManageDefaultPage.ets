import { router } from '@kit.ArkUI';
import { hilog } from '@kit.PerformanceAnalysisKit';

const TAG = 'HourlyTrendDisplayManageDefaultPage';

interface TrendTag {
  id: string;
  label: string;
}

@Entry
@Component
struct HourlyTrendDisplayManageDefaultPage {
  @State private activeTags: TrendTag[] = [
    { id: 'tag_conditions', label: 'Conditions' },
    { id: 'tag_aqi', label: 'Air quality' },
    { id: 'tag_wind', label: 'Wind' },
    { id: 'tag_uv', label: 'UV index' },
    { id: 'tag_precipitation', label: 'Precipitation' },
    { id: 'tag_feels_like', label: 'Feels like' },
    { id: 'tag_humidity_dew_point', label: 'Humidity / Dew point' },
    { id: 'tag_pressure', label: 'Pressure' },
    { id: 'tag_cloud_cover', label: 'Cloud cover' },
    { id: 'tag_visibility', label: 'Visibility' }
  ];

  @State private removedTags: TrendTag[] = [];

  private onBackClick(): void {
    router.back();
  }

  private onDeleteTag(index: number): void {
    if (index < 0 || index >= this.activeTags.length) {
      return;
    }
    const removed: TrendTag = this.activeTags[index];
    hilog.info(0x0000, TAG, 'delete tag -> %{public}s', removed.label);
    this.activeTags = this.activeTags.filter((_, i) => i !== index);
    this.removedTags = [...this.removedTags, removed];
  }

  private onRestoreTag(index: number): void {
    if (index < 0 || index >= this.removedTags.length) {
      return;
    }
    const restored: TrendTag = this.removedTags[index];
    hilog.info(0x0000, TAG, 'restore tag -> %{public}s', restored.label);
    this.removedTags = this.removedTags.filter((_, i) => i !== index);
    this.activeTags = [...this.activeTags, restored];
  }

  private onSortDragStart(index: number): void {
    hilog.info(0x0000, TAG, 'sort drag start at index %{public}d', index);
  }

  build() {
    Column() {
      this.TopBar()
      Scroll() {
        Column() {
          Text('Tap to drag the list items to sort')
            .fontSize(13)
            .fontColor($r('app.color.md_theme_onSurfaceVariant'))
            .width('100%')
            .padding({ left: 16, right: 16, top: 12, bottom: 12 })
            .textAlign(TextAlign.Start)

          this.ActiveList()

          if (this.removedTags.length > 0) {
            Divider()
              .width('100%')
              .margin({ top: 12, bottom: 12 })
              .color($r('app.color.outline'))

            this.RemovedList()
          }
        }
        .width('100%')
        .padding({ left: 12, right: 12, bottom: 24 })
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

      Text('Hourly trends')
        .fontSize(24)
        .fontWeight(FontWeight.Medium)
        .fontColor($r('app.color.md_theme_onBackground'))
        .layoutWeight(1)
        .padding({ left: 16 })
        .textAlign(TextAlign.Start)
    }
    .width('100%')
    .height(64)
    .padding({ top: 8, bottom: 8 })
    .alignItems(VerticalAlign.Center)
  }

  @Builder
  ActiveList() {
    List({ space: 8 }) {
      ForEach(this.activeTags, (tag: TrendTag, index: number) => {
        ListItem() {
          this.ActiveTagCard(tag, index)
        }
      }, (tag: TrendTag) => tag.id)
    }
    .id('recyclerView')
    .width('100%')
    .height(this.activeTags.length * 72)
  }

  @Builder
  ActiveTagCard(tag: TrendTag, index: number) {
    Row() {
      Image($r('app.media.ic_drag'))
        .width(24)
        .height(24)
        .fillColor($r('app.color.md_theme_onSurfaceVariant'))
        .id('item_card_display_sortButton')
        .accessibilityText('Tap to drag the list items to sort')
        .onClick(() => this.onSortDragStart(index))

      Text(tag.label)
        .fontSize(16)
        .fontWeight(FontWeight.Medium)
        .fontColor($r('app.color.md_theme_onSurface'))
        .layoutWeight(1)
        .padding({ left: 16, right: 16 })
        .textAlign(TextAlign.Start)

      Image($r('app.media.ic_delete'))
        .width(24)
        .height(24)
        .fillColor($r('app.color.md_theme_onSurfaceVariant'))
        .id('item_card_display_deleteBtn')
        .accessibilityText('Delete this item')
        .onClick(() => this.onDeleteTag(index))
    }
    .id('item_card_display_container')
    .accessibilityText('Tap to drag the list items to sort')
    .width('100%')
    .padding(16)
    .backgroundColor($r('app.color.md_theme_surface'))
    .borderRadius(16)
    .alignItems(VerticalAlign.Center)
  }

  @Builder
  RemovedList() {
    List({ space: 8 }) {
      ForEach(this.removedTags, (tag: TrendTag, index: number) => {
        ListItem() {
          this.RemovedTagCard(tag, index)
        }
      }, (tag: TrendTag) => `removed_${tag.id}`)
    }
    .id('bottomRecyclerView')
    .width('100%')
    .height(this.removedTags.length * 60)
  }

  @Builder
  RemovedTagCard(tag: TrendTag, index: number) {
    Row() {
      Text(tag.label)
        .fontSize(16)
        .fontColor($r('app.color.md_theme_onSurface'))
        .layoutWeight(1)
        .textAlign(TextAlign.Start)
    }
    .width('100%')
    .padding(12)
    .backgroundColor($r('app.color.md_theme_surfaceVariant'))
    .borderRadius(12)
    .alignItems(VerticalAlign.Center)
    .onClick(() => this.onRestoreTag(index))
  }
}
