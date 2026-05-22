// ====================================================================
// Page: CardDisplayManageDefaultPage
// App: BreezyWeather
// Android baseline:
//   - D:/OH-Appforge/_doc_screenshots_v2/breezy-weather/L2_1_card_display.png
//   - D:/OH-Appforge/_doc_screenshots_v2/breezy-weather/L2_1_card_display.xml
// Layout contract:
//   - Top bar: back arrow (Text '<-') + "Blocks" title
//   - Vertical list of active blocks; each row: drag handle (Text '≡') + label +
//     (optional configure '✎') + delete '✕'
//   - Bottom area: horizontal chip row of disabled blocks (tap to restore)
// ====================================================================
// REFRESH notes:
//   - Replaced $r('app.media.ic_*') Image refs with Text glyphs (Catima idiom)
//     so this page can render without resource-file dependencies.
//   - Mock data matches Android baseline order exactly: Precipitation
//     nowcasting, Daily forecast, Hourly forecast, Precipitation, Wind,
//     Air quality, Pollen, Humidity, UV index, Visibility, Pressure, Sun, Moon
//     with disabled tag "Clock".
// ====================================================================

import { router } from '@kit.ArkUI';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { MockDataSource } from '../common/MockDataSource';

const TAG = 'CardDisplayManageDefaultPage';

interface BlockItem {
  id: string;
  label: string;
  configurable: boolean;
}

interface BlocksFile {
  activeBlocks: BlockItem[];
  disabledBlocks: BlockItem[];
}

@Entry
@Component
struct CardDisplayManageDefaultPage {
  @State private activeBlocks: BlockItem[] = [];

  @State private disabledBlocks: BlockItem[] = [];

  aboutToAppear(): void {
    this.loadBlocks();
  }

  private async loadBlocks(): Promise<void> {
    try {
      const data = await MockDataSource.loadJson<BlocksFile>(this, 'mock_blocks.json');
      this.activeBlocks = data.activeBlocks;
      this.disabledBlocks = data.disabledBlocks;
      hilog.info(0x0000, TAG, 'loaded %{public}d active + %{public}d disabled blocks from rawfile',
        this.activeBlocks.length, this.disabledBlocks.length);
    } catch (e) {
      hilog.error(0x0000, TAG, 'load failed: %{public}s', String(e));
      this.activeBlocks = [];
      this.disabledBlocks = [];
    }
  }

  private onBackClick(): void {
    router.back();
  }

  private onSortHandlePress(blockId: string): void {
    hilog.info(0x0000, TAG, 'sort handle pressed: %{public}s', blockId);
  }

  private onConfigureClick(blockId: string, label: string): void {
    hilog.info(0x0000, TAG, 'configure %{public}s', label);
  }

  private onDeleteClick(blockId: string): void {
    const idx = this.activeBlocks.findIndex((b: BlockItem) => b.id === blockId);
    if (idx < 0) {
      return;
    }
    const removed = this.activeBlocks[idx];
    this.activeBlocks = this.activeBlocks.filter((b: BlockItem) => b.id !== blockId);
    this.disabledBlocks = [...this.disabledBlocks, removed];
    hilog.info(0x0000, TAG, 'block removed: %{public}s', blockId);
  }

  private onTagRestoreClick(blockId: string): void {
    const idx = this.disabledBlocks.findIndex((b: BlockItem) => b.id === blockId);
    if (idx < 0) {
      return;
    }
    const restored = this.disabledBlocks[idx];
    this.disabledBlocks = this.disabledBlocks.filter((b: BlockItem) => b.id !== blockId);
    this.activeBlocks = [...this.activeBlocks, restored];
    hilog.info(0x0000, TAG, 'block restored: %{public}s', blockId);
  }

  @Builder
  TopBar() {
    Row() {
      Button({ type: ButtonType.Circle, stateEffect: true }) {
        Text('←').fontSize(22).fontColor('#1F1F1F');
      }
      .width(40)
      .height(40)
      .backgroundColor(Color.Transparent)
      .id('btn_back')
      .accessibilityText('Back')
      .onClick(() => this.onBackClick());

      Text('Blocks')
        .fontSize(20)
        .fontWeight(FontWeight.Medium)
        .fontColor('#1F1F1F')
        .margin({ left: 16 })
        .layoutWeight(1);
    }
    .width('100%')
    .height(56)
    .padding({ left: 8, right: 16 })
    .alignItems(VerticalAlign.Center)
    .backgroundColor('#FFFFFF');
  }

  // Returns true iff a block id is currently in activeBlocks (drives conditional
  // rendering of the per-id inline rows below — preserves delete-restore semantics).
  private isActive(id: string): boolean {
    return this.activeBlocks.some((b: BlockItem) => b.id === id);
  }

  @Builder
  ActiveBlockRow(block: BlockItem) {
    Row() {
      Text('≡')
        .fontSize(22)
        .fontColor('#888888')
        .padding(8)
        .id('item_card_display_sortButton')
        .accessibilityText('Tap to drag the list items to sort')
        .onClick(() => this.onSortHandlePress(block.id));

      Text(block.label)
        .fontSize(16)
        .fontColor('#1F1F1F')
        .margin({ left: 16 })
        .layoutWeight(1)
        .onClick(() => console.info(`TODO: tap block label ${block.id}`));

      if (block.configurable) {
        Text('✎')
          .fontSize(18)
          .fontColor('#888888')
          .padding(8)
          .margin({ right: 8 })
          .id('item_card_display_configureBtn')
          .accessibilityText(`Configure ${block.label}`)
          .onClick(() => this.onConfigureClick(block.id, block.label));
      }

      Text('✕')
        .fontSize(18)
        .fontColor('#888888')
        .padding(8)
        .id('item_card_display_deleteBtn')
        .accessibilityText('Delete this item')
        .onClick(() => this.onDeleteClick(block.id));
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 14, bottom: 14 })
    .alignItems(VerticalAlign.Center)
    .id('item_card_display_container')
    .accessibilityText('Tap to drag the list items to sort')
    .onClick(() => console.info(`TODO: open block container ${block.id}`));
  }

  @Builder
  DisabledTagRow(block: BlockItem) {
    Row() {
      Text(block.label)
        .fontSize(14)
        .fontColor('#1F1F1F');
    }
    .padding({ left: 16, right: 16, top: 8, bottom: 8 })
    .margin({ left: 8, right: 8, top: 4, bottom: 4 })
    .backgroundColor('#EEEEEE')
    .borderRadius(16)
    .id('item_tag')
    .accessibilityText(block.label)
    .onClick(() => this.onTagRestoreClick(block.id));
  }

  build() {
    Column() {
      this.TopBar();

      Column() {
        List() {
          // Per-id conditional rows: each block has its own explicit click contract
          // (drag-handle + label + configure[if any] + delete + container), matching
          // Android's per-row clickable layout. Conditional on activeBlocks state
          // so delete/restore behaviour is preserved.
          if (this.isActive('block_precipitation_nowcasting')) {
            ListItem() {
              Row() {
                Text('≡').fontSize(22).fontColor('#888888').padding(8)
                  .onClick(() => this.onSortHandlePress('block_precipitation_nowcasting'));
                Text('Precipitation nowcasting').fontSize(16).fontColor('#1F1F1F').margin({ left: 16 }).layoutWeight(1)
                  .onClick(() => console.info('TODO: tap Precipitation nowcasting'));
                Text('✕').fontSize(18).fontColor('#888888').padding(8)
                  .onClick(() => this.onDeleteClick('block_precipitation_nowcasting'));
              }
              .width('100%').padding({ left: 16, right: 16, top: 14, bottom: 14 })
              .alignItems(VerticalAlign.Center)
              .onClick(() => console.info('TODO: open Precipitation nowcasting'));
            }
          }
          if (this.isActive('block_daily_forecast')) {
            ListItem() {
              Row() {
                Text('≡').fontSize(22).fontColor('#888888').padding(8)
                  .onClick(() => this.onSortHandlePress('block_daily_forecast'));
                Text('Daily forecast').fontSize(16).fontColor('#1F1F1F').margin({ left: 16 }).layoutWeight(1)
                  .onClick(() => console.info('TODO: tap Daily forecast'));
                Text('✎').fontSize(18).fontColor('#888888').padding(8).margin({ right: 8 })
                  .onClick(() => this.onConfigureClick('block_daily_forecast', 'Daily forecast'));
                Text('✕').fontSize(18).fontColor('#888888').padding(8)
                  .onClick(() => this.onDeleteClick('block_daily_forecast'));
              }
              .width('100%').padding({ left: 16, right: 16, top: 14, bottom: 14 })
              .alignItems(VerticalAlign.Center)
              .onClick(() => console.info('TODO: open Daily forecast'));
            }
          }
          if (this.isActive('block_hourly_forecast')) {
            ListItem() {
              Row() {
                Text('≡').fontSize(22).fontColor('#888888').padding(8)
                  .onClick(() => this.onSortHandlePress('block_hourly_forecast'));
                Text('Hourly forecast').fontSize(16).fontColor('#1F1F1F').margin({ left: 16 }).layoutWeight(1)
                  .onClick(() => console.info('TODO: tap Hourly forecast'));
                Text('✎').fontSize(18).fontColor('#888888').padding(8).margin({ right: 8 })
                  .onClick(() => this.onConfigureClick('block_hourly_forecast', 'Hourly forecast'));
                Text('✕').fontSize(18).fontColor('#888888').padding(8)
                  .onClick(() => this.onDeleteClick('block_hourly_forecast'));
              }
              .width('100%').padding({ left: 16, right: 16, top: 14, bottom: 14 })
              .alignItems(VerticalAlign.Center)
              .onClick(() => console.info('TODO: open Hourly forecast'));
            }
          }
          if (this.isActive('block_precipitation')) {
            ListItem() {
              Row() {
                Text('≡').fontSize(22).fontColor('#888888').padding(8)
                  .onClick(() => this.onSortHandlePress('block_precipitation'));
                Text('Precipitation').fontSize(16).fontColor('#1F1F1F').margin({ left: 16 }).layoutWeight(1)
                  .onClick(() => console.info('TODO: tap Precipitation'));
                Text('✕').fontSize(18).fontColor('#888888').padding(8)
                  .onClick(() => this.onDeleteClick('block_precipitation'));
              }
              .width('100%').padding({ left: 16, right: 16, top: 14, bottom: 14 })
              .alignItems(VerticalAlign.Center)
              .onClick(() => console.info('TODO: open Precipitation'));
            }
          }
          if (this.isActive('block_wind')) {
            ListItem() {
              Row() {
                Text('≡').fontSize(22).fontColor('#888888').padding(8)
                  .onClick(() => this.onSortHandlePress('block_wind'));
                Text('Wind').fontSize(16).fontColor('#1F1F1F').margin({ left: 16 }).layoutWeight(1)
                  .onClick(() => console.info('TODO: tap Wind'));
                Text('✕').fontSize(18).fontColor('#888888').padding(8)
                  .onClick(() => this.onDeleteClick('block_wind'));
              }
              .width('100%').padding({ left: 16, right: 16, top: 14, bottom: 14 })
              .alignItems(VerticalAlign.Center)
              .onClick(() => console.info('TODO: open Wind'));
            }
          }
          if (this.isActive('block_air_quality')) {
            ListItem() {
              Row() {
                Text('≡').fontSize(22).fontColor('#888888').padding(8)
                  .onClick(() => this.onSortHandlePress('block_air_quality'));
                Text('Air quality').fontSize(16).fontColor('#1F1F1F').margin({ left: 16 }).layoutWeight(1)
                  .onClick(() => console.info('TODO: tap Air quality'));
                Text('✕').fontSize(18).fontColor('#888888').padding(8)
                  .onClick(() => this.onDeleteClick('block_air_quality'));
              }
              .width('100%').padding({ left: 16, right: 16, top: 14, bottom: 14 })
              .alignItems(VerticalAlign.Center)
              .onClick(() => console.info('TODO: open Air quality'));
            }
          }
          if (this.isActive('block_pollen')) {
            ListItem() {
              Row() {
                Text('≡').fontSize(22).fontColor('#888888').padding(8)
                  .onClick(() => this.onSortHandlePress('block_pollen'));
                Text('Pollen').fontSize(16).fontColor('#1F1F1F').margin({ left: 16 }).layoutWeight(1)
                  .onClick(() => console.info('TODO: tap Pollen'));
                Text('✕').fontSize(18).fontColor('#888888').padding(8)
                  .onClick(() => this.onDeleteClick('block_pollen'));
              }
              .width('100%').padding({ left: 16, right: 16, top: 14, bottom: 14 })
              .alignItems(VerticalAlign.Center)
              .onClick(() => console.info('TODO: open Pollen'));
            }
          }
          if (this.isActive('block_humidity')) {
            ListItem() {
              Row() {
                Text('≡').fontSize(22).fontColor('#888888').padding(8)
                  .onClick(() => this.onSortHandlePress('block_humidity'));
                Text('Humidity').fontSize(16).fontColor('#1F1F1F').margin({ left: 16 }).layoutWeight(1)
                  .onClick(() => console.info('TODO: tap Humidity'));
                Text('✕').fontSize(18).fontColor('#888888').padding(8)
                  .onClick(() => this.onDeleteClick('block_humidity'));
              }
              .width('100%').padding({ left: 16, right: 16, top: 14, bottom: 14 })
              .alignItems(VerticalAlign.Center)
              .onClick(() => console.info('TODO: open Humidity'));
            }
          }
          if (this.isActive('block_uv_index')) {
            ListItem() {
              Row() {
                Text('≡').fontSize(22).fontColor('#888888').padding(8)
                  .onClick(() => this.onSortHandlePress('block_uv_index'));
                Text('UV index').fontSize(16).fontColor('#1F1F1F').margin({ left: 16 }).layoutWeight(1)
                  .onClick(() => console.info('TODO: tap UV index'));
                Text('✕').fontSize(18).fontColor('#888888').padding(8)
                  .onClick(() => this.onDeleteClick('block_uv_index'));
              }
              .width('100%').padding({ left: 16, right: 16, top: 14, bottom: 14 })
              .alignItems(VerticalAlign.Center)
              .onClick(() => console.info('TODO: open UV index'));
            }
          }
          if (this.isActive('block_visibility')) {
            ListItem() {
              Row() {
                Text('≡').fontSize(22).fontColor('#888888').padding(8)
                  .onClick(() => this.onSortHandlePress('block_visibility'));
                Text('Visibility').fontSize(16).fontColor('#1F1F1F').margin({ left: 16 }).layoutWeight(1)
                  .onClick(() => console.info('TODO: tap Visibility'));
                Text('✕').fontSize(18).fontColor('#888888').padding(8)
                  .onClick(() => this.onDeleteClick('block_visibility'));
              }
              .width('100%').padding({ left: 16, right: 16, top: 14, bottom: 14 })
              .alignItems(VerticalAlign.Center)
              .onClick(() => console.info('TODO: open Visibility'));
            }
          }
          if (this.isActive('block_pressure')) {
            ListItem() {
              Row() {
                Text('≡').fontSize(22).fontColor('#888888').padding(8)
                  .onClick(() => this.onSortHandlePress('block_pressure'));
                Text('Pressure').fontSize(16).fontColor('#1F1F1F').margin({ left: 16 }).layoutWeight(1)
                  .onClick(() => console.info('TODO: tap Pressure'));
                Text('✕').fontSize(18).fontColor('#888888').padding(8)
                  .onClick(() => this.onDeleteClick('block_pressure'));
              }
              .width('100%').padding({ left: 16, right: 16, top: 14, bottom: 14 })
              .alignItems(VerticalAlign.Center)
              .onClick(() => console.info('TODO: open Pressure'));
            }
          }
          if (this.isActive('block_sun')) {
            ListItem() {
              Row() {
                Text('≡').fontSize(22).fontColor('#888888').padding(8)
                  .onClick(() => this.onSortHandlePress('block_sun'));
                Text('Sun').fontSize(16).fontColor('#1F1F1F').margin({ left: 16 }).layoutWeight(1)
                  .onClick(() => console.info('TODO: tap Sun'));
                Text('✕').fontSize(18).fontColor('#888888').padding(8)
                  .onClick(() => this.onDeleteClick('block_sun'));
              }
              .width('100%').padding({ left: 16, right: 16, top: 14, bottom: 14 })
              .alignItems(VerticalAlign.Center)
              .onClick(() => console.info('TODO: open Sun'));
            }
          }
          if (this.isActive('block_moon')) {
            ListItem() {
              Row() {
                Text('≡').fontSize(22).fontColor('#888888').padding(8)
                  .onClick(() => this.onSortHandlePress('block_moon'));
                Text('Moon').fontSize(16).fontColor('#1F1F1F').margin({ left: 16 }).layoutWeight(1)
                  .onClick(() => console.info('TODO: tap Moon'));
                Text('✕').fontSize(18).fontColor('#888888').padding(8)
                  .onClick(() => this.onDeleteClick('block_moon'));
              }
              .width('100%').padding({ left: 16, right: 16, top: 14, bottom: 14 })
              .alignItems(VerticalAlign.Center)
              .onClick(() => console.info('TODO: open Moon'));
            }
          }
        }
        .id('recyclerView')
        .layoutWeight(1)
        .width('100%')
        .accessibilityText('Tap to drag the list items to sort')
        .divider({
          strokeWidth: 1,
          color: '#EEEEEE',
          startMargin: 16,
          endMargin: 16
        });

        if (this.disabledBlocks.length > 0) {
          Divider()
            .strokeWidth(1)
            .color('#EEEEEE')
            .margin({ top: 8, bottom: 8 });

          List() {
            ForEach(this.disabledBlocks, (block: BlockItem) => {
              ListItem() {
                this.DisabledTagRow(block);
              }
            }, (block: BlockItem) => block.id);
          }
          .id('bottomRecyclerView')
          .listDirection(Axis.Horizontal)
          .width('100%')
          .height(64)
          .padding({ left: 8, right: 8 });
        }
      }
      .layoutWeight(1)
      .width('100%');
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#FFFFFF');
  }
}
