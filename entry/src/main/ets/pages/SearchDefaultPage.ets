import { router } from '@kit.ArkUI';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { BusinessError } from '@kit.BasicServicesKit';

const TAG = 'SearchDefaultPage';

@Entry
@Component
struct SearchDefaultPage {
  @State private query: string = '';

  aboutToAppear(): void {
    hilog.info(0x0000, TAG, 'aboutToAppear');
  }

  private onQueryChange(value: string): void {
    this.query = value;
  }

  private onSearchSubmit(): void {
    if (this.query.length === 0) {
      hilog.info(0x0000, TAG, 'empty query, skip search');
      return;
    }
    hilog.info(0x0000, TAG, 'submit search: %{public}s', this.query);
    router.pushUrl({ url: 'pages/SearchLoadingPage', params: { query: this.query } })
      .catch((err: BusinessError) => {
        hilog.error(0x0000, TAG, 'nav to SearchLoadingPage failed: %{public}s', err.message);
      });
  }

  private onChangeSourceClick(): void {
    router.pushUrl({ url: 'pages/DialogLocationSearchSourcePage' })
      .catch((err: BusinessError) => {
        hilog.error(0x0000, TAG, 'nav to DialogLocationSearchSourcePage failed: %{public}s', err.message);
      });
  }

  build() {
    Column() {
      // Search bar
      Row() {
        Image($r('app.media.ic_search'))
          .width(24)
          .height(24)
          .fillColor($r('app.color.colorTextDark'))
          .margin({ left: 16, right: 16 });
        TextInput({ text: this.query, placeholder: 'Search for a location…' })
          .id('search_input')
          .accessibilityText('Search for a location…')
          .placeholderColor($r('app.color.colorTextGrey'))
          .placeholderFont({ size: 16 })
          .fontSize(16)
          .fontColor($r('app.color.colorTextDark'))
          .backgroundColor(Color.Transparent)
          .borderRadius(0)
          .enterKeyType(EnterKeyType.Search)
          .layoutWeight(1)
          .onChange((v: string) => this.onQueryChange(v))
          .onSubmit(() => this.onSearchSubmit());
      }
      .width('100%')
      .height(56)
      .alignItems(VerticalAlign.Center);

      Divider()
        .width('100%')
        .strokeWidth(1)
        .color($r('app.color.outline'));

      // Empty result region
      Column()
        .layoutWeight(1)
        .width('100%');

      // Bottom attribution + FAB
      Row() {
        Text('Location results by Open-Meteo (CC BY 4.0) • GeoNames')
          .id('attribution_text')
          .fontSize(13)
          .fontColor($r('app.color.colorTextGrey'))
          .layoutWeight(1)
          .margin({ left: 16, right: 12 });
        Button({ type: ButtonType.Normal }) {
          Image($r('app.media.ic_settings'))
            .width(24)
            .height(24)
            .fillColor($r('app.color.md_theme_onPrimaryContainer'));
        }
        .id('fab_change_source')
        .accessibilityText('Change location search source')
        .width(56)
        .height(56)
        .borderRadius(16)
        .backgroundColor($r('app.color.md_theme_primaryContainer'))
        .margin({ right: 16 })
        .onClick(() => this.onChangeSourceClick());
      }
      .width('100%')
      .padding({ top: 8, bottom: 24 })
      .alignItems(VerticalAlign.Center);
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.md_theme_background'));
  }
}
