import { router } from '@kit.ArkUI';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { BusinessError } from '@kit.BasicServicesKit';
import { common, Want } from '@kit.AbilityKit';

const TAG = 'PrivacyPolicyDefaultPage';

interface ProviderPolicy {
  name: string;
  url: string;
}

@Entry
@Component
struct PrivacyPolicyDefaultPage {
  @State private providers: ProviderPolicy[] = [
    { name: 'No Name Weather', url: '' },
    { name: 'AccuWeather', url: 'https://www.accuweather.com/en/privacy' },
    { name: 'AEMET (Spain)', url: 'https://www.aemet.es/es/nota_legal' },
    { name: 'Atmo Auvergne-Rhône-Alpes (France)', url: 'https://www.atmo-auvergnerhonealpes.fr/article/politique-de-confidentialite' },
    { name: 'Atmo France', url: 'https://www.atmo-france.org/article/politique-de-confidentialite' },
    { name: 'ATMO GrandEst (France)', url: 'https://www.atmo-grandest.eu/article/politique-de-confidentialite' },
    { name: 'Atmo Hauts-de-France (France)', url: 'https://www.atmo-hdf.fr/article/donnees-personnelles' },
    { name: 'AtmoSud (France)', url: '' }
  ];

  aboutToAppear(): void {
    hilog.info(0x0000, TAG, 'page entered');
  }

  private onBackClick(): void {
    router.back();
  }

  private onProviderClick(url: string): void {
    if (url.length === 0) {
      hilog.info(0x0000, TAG, 'provider tapped with no URL');
      return;
    }
    try {
      const ctx = getContext(this) as common.UIAbilityContext;
      const want: Want = {
        action: 'ohos.want.action.viewData',
        uri: url
      };
      ctx.startAbility(want).catch((err: BusinessError) => {
        hilog.error(0x0000, TAG, `open link failed: ${err.message}`);
      });
    } catch (err) {
      hilog.error(0x0000, TAG, `open link error: ${JSON.stringify(err)}`);
    }
  }

  build() {
    Column() {
      // Top app bar
      Row() {
        Button({ type: ButtonType.Circle, stateEffect: true }) {
          Image($r('app.media.ic_toolbar_back'))
            .width(24)
            .height(24)
            .fillColor($r('app.color.colorTextDark'))
        }
        .width(48)
        .height(48)
        .backgroundColor(Color.Transparent)
        .id('action_back')
        .accessibilityText('Back')
        .onClick(() => this.onBackClick());

        Text($r('app.string.about_privacy_policy'))
          .fontSize(20)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.colorTextDark'))
          .margin({ left: 8 })
          .layoutWeight(1);
      }
      .width('100%')
      .height(56)
      .padding({ left: 8, right: 16 })
      .alignItems(VerticalAlign.Center);

      // Large title row
      Row() {
        Text('Privacy policy')
          .fontSize(28)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.colorTextDark'));
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 12, bottom: 16 })
      .alignItems(VerticalAlign.Center);

      // Provider list
      List({ space: 8 }) {
        ForEach(this.providers, (item: ProviderPolicy, index: number) => {
          ListItem() {
            Column() {
              Text(item.name)
                .fontSize(16)
                .fontWeight(FontWeight.Medium)
                .fontColor($r('app.color.colorTextDark'))
                .width('100%');
              if (item.url.length > 0) {
                Text(item.url)
                  .fontSize(13)
                  .fontColor($r('app.color.colorTextDark2nd'))
                  .margin({ top: 6 })
                  .width('100%');
              }
            }
            .alignItems(HorizontalAlign.Start)
            .width('100%')
            .padding({ left: 16, right: 16, top: 14, bottom: 14 })
            .onClick(() => this.onProviderClick(item.url));
          }
        }, (item: ProviderPolicy, index: number) => `${index}_${item.name}`)
      }
      .layoutWeight(1)
      .width('100%')
      .divider({ strokeWidth: 0.5, color: $r('app.color.outline'), startMargin: 16, endMargin: 16 });
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.md_theme_background'));
  }
}
