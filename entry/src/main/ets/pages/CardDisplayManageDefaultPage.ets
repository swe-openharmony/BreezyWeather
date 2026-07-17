// Page: CardDisplayManageDefaultPage

import { router } from '@kit.ArkUI';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { preferences } from '@kit.ArkData';
import { common } from '@kit.AbilityKit';
import { MockDataSource } from '../common/MockDataSource';

const TAG = 'CardDisplayManageDefaultPage';
const STORE = 'breezy_blocks';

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
  // master id→item table (every known block), for restore/persist reconstruction
  private allBlocks: BlockItem[] = [];
  private dragFromIndex: number = -1;
  private activeScroller: Scroller = new Scroller();

  aboutToAppear(): void {
    this.loadBlocks();
  }

  aboutToDisappear(): void {
    // Persist current order + membership on leave (spec 场景二/三 整页约束).
    this.persist();
  }

  private async loadBlocks(): Promise<void> {
    try {
      const data = await MockDataSource.loadJson<BlocksFile>(this, 'mock_blocks.json');
      this.allBlocks = data.activeBlocks.concat(data.disabledBlocks);
      const store = await preferences.getPreferences(getContext(this) as common.UIAbilityContext, { name: STORE });
      const activeCsv = await store.get('active_ids', '') as string;
      const disabledCsv = await store.get('disabled_ids', '') as string;
      if (activeCsv.length > 0) {
        this.activeBlocks = this.rebuild(activeCsv);
        this.disabledBlocks = this.rebuild(disabledCsv);
      } else {
        this.activeBlocks = data.activeBlocks;
        this.disabledBlocks = data.disabledBlocks;
      }
    } catch (e) {
      hilog.error(0x0000, TAG, 'load failed: %{public}s', String(e));
    }
  }

  private rebuild(csv: string): BlockItem[] {
    const out: BlockItem[] = [];
    if (csv.length === 0) {
      return out;
    }
    for (const id of csv.split(',')) {
      for (const b of this.allBlocks) {
        if (b.id === id) {
          out.push(b);
          break;
        }
      }
    }
    return out;
  }

  private async persist(): Promise<void> {
    try {
      const store = await preferences.getPreferences(getContext(this) as common.UIAbilityContext, { name: STORE });
      await store.put('active_ids', this.activeBlocks.map((b: BlockItem) => b.id).join(','));
      await store.put('disabled_ids', this.disabledBlocks.map((b: BlockItem) => b.id).join(','));
      await store.flush();
    } catch (e) {
      hilog.error(0x0000, TAG, 'persist failed: %{public}s', String(e));
    }
  }

  private onConfigureClick(blockId: string): void {
    if (blockId === 'block_daily_forecast') {
      router.pushUrl({ url: 'pages/DailyTrendDisplayManageDefaultPage' });
    } else if (blockId === 'block_hourly_forecast') {
      router.pushUrl({ url: 'pages/HourlyTrendDisplayManageDefaultPage' });
    }
  }

  private onDeleteClick(blockId: string): void {
    const idx = this.activeBlocks.findIndex((b: BlockItem) => b.id === blockId);
    if (idx < 0) {
      return;
    }
    const removed = this.activeBlocks[idx];
    this.activeBlocks = this.activeBlocks.filter((b: BlockItem) => b.id !== blockId);
    this.disabledBlocks = this.disabledBlocks.concat([removed]);
  }

  private onTagRestoreClick(blockId: string): void {
    const idx = this.disabledBlocks.findIndex((b: BlockItem) => b.id === blockId);
    if (idx < 0) {
      return;
    }
    const restored = this.disabledBlocks[idx];
    this.disabledBlocks = this.disabledBlocks.filter((b: BlockItem) => b.id !== blockId);
    this.activeBlocks = this.activeBlocks.concat([restored]);   // append to end (场景三 step 3)
    // The restored row is appended below the active List viewport. Bring the
    // newly restored item into view so the completed transition is observable.
    this.activeScroller.scrollToIndex(this.activeBlocks.length - 1, true,
      ScrollAlign.END);
  }

  private reorder(from: number, to: number): void {
    if (from < 0 || from >= this.activeBlocks.length) {
      return;
    }
    const arr = this.activeBlocks.slice();
    const moved = arr.splice(from, 1)[0];
    let dest = to;
    if (dest < 0) {
      dest = 0;
    }
    if (dest > arr.length) {
      dest = arr.length;
    }
    arr.splice(dest, 0, moved);
    this.activeBlocks = arr;
  }

  @Builder
  TopBar() {
    Row() {
      Button({ type: ButtonType.Circle, stateEffect: true }) {
        Text('←').fontSize(22).fontColor('#1F1F1F');
      }
      .width(40).height(40).backgroundColor(Color.Transparent)
      .accessibilityText('Back')
      .onClick(() => router.back());

      Text('Blocks').fontSize(20).fontWeight(FontWeight.Medium).fontColor('#1F1F1F')
        .margin({ left: 16 }).layoutWeight(1);
    }
    .width('100%').height(56).padding({ left: 8, right: 16 })
    .alignItems(VerticalAlign.Center).backgroundColor('#FFFFFF');
  }

  @Builder
  ActiveBlockRow(block: BlockItem) {
    Row() {
      Text('≡').fontSize(22).fontColor('#888888').padding(8)
        .accessibilityText('Tap to drag the list items to sort');
      Text(block.label).fontSize(16).fontColor('#1F1F1F').margin({ left: 16 }).layoutWeight(1);
      if (block.configurable) {
        Text('✎').fontSize(18).fontColor('#888888').padding(8).margin({ right: 8 })
          .accessibilityText(`Configure ${block.label}`)
          .onClick(() => this.onConfigureClick(block.id));
      }
      Text('✕').fontSize(18).fontColor('#888888').padding(8)
        .accessibilityText(`Delete ${block.label}`)
        .onClick(() => this.onDeleteClick(block.id));
    }
    .width('100%').padding({ left: 16, right: 16, top: 14, bottom: 14 })
    .alignItems(VerticalAlign.Center);
  }

  @Builder
  DragPreview(block: BlockItem) {
    Text(block.label).fontSize(16).fontColor('#1F1F1F')
      .padding(14).backgroundColor('#F0F0F0');
  }

  @Builder
  DisabledTagRow(block: BlockItem) {
    Row() {
      Text(block.label).fontSize(14).fontColor('#1F1F1F');
    }
    .padding({ left: 16, right: 16, top: 8, bottom: 8 })
    .margin({ left: 8, right: 8, top: 4, bottom: 4 })
    .backgroundColor('#EEEEEE').borderRadius(16)
    .accessibilityText(block.label)
    .onClick(() => this.onTagRestoreClick(block.id));
  }

  build() {
    Column() {
      this.TopBar();

      Column() {
        List({ scroller: this.activeScroller }) {
          ForEach(this.activeBlocks, (block: BlockItem) => {
            ListItem() {
              this.ActiveBlockRow(block);
            }
          }, (block: BlockItem) => block.id);
        }
        .layoutWeight(1).width('100%')
        .divider({ strokeWidth: 1, color: '#EEEEEE', startMargin: 16, endMargin: 16 })
        .editMode(true)
        .onItemDragStart((event: ItemDragInfo, itemIndex: number) => {
          this.dragFromIndex = itemIndex;
          return this.DragPreview(this.activeBlocks[itemIndex]);
        })
        .onItemDrop((event: ItemDragInfo, itemIndex: number, insertIndex: number, isSuccess: boolean) => {
          if (isSuccess) {
            this.reorder(this.dragFromIndex, insertIndex);
          }
        });

        if (this.disabledBlocks.length > 0) {
          Divider().strokeWidth(1).color('#EEEEEE').margin({ top: 8, bottom: 8 });
          List() {
            ForEach(this.disabledBlocks, (block: BlockItem) => {
              ListItem() {
                this.DisabledTagRow(block);
              }
            }, (block: BlockItem) => block.id);
          }
          .width('100%').padding({ left: 8, right: 8 });
        }
      }
      .layoutWeight(1).width('100%');
    }
    .width('100%').height('100%').backgroundColor('#FFFFFF');
  }
}
