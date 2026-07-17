import { router } from '@kit.ArkUI';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { BusinessError } from '@kit.BasicServicesKit';

const TAG = 'AboutDefaultPage';

interface AboutRow {
  id: string;
  label: string;
  route?: string;
  url?: string;
}

interface Contributor {
  id: string;
  name: string;
  description?: string;
  url?: string;
}

@Entry
@Component
struct AboutDefaultPage {
  @State private aboutRows: AboutRow[] = [
    {
      id: 'row_privacy_policy',
      label: 'Privacy policy',
      route: 'pages/PrivacyPolicyDefaultPage'
    },
    {
      id: 'row_dependencies',
      label: 'Dependencies',
      route: 'pages/DependenciesDefaultPage'
    }
  ];

  @State private contributors: Contributor[] = [
    {
      id: 'contrib_julien_papasian',
      name: 'Julien Papasian',
      url: 'https://github.com/papjul'
    },
    {
      id: 'contrib_wangdayeeeeee',
      name: 'WangDaYeeeeee',
      description: 'Developer of the original project Geometric Weather',
      url: 'https://github.com/WangDaYeeeeee'
    },
    {
      id: 'contrib_min7_i',
      name: 'min7-i',
      url: 'https://github.com/min7-i'
    },
    {
      id: 'contrib_chunshek',
      name: 'chunshek',
      url: 'https://github.com/chunshek'
    },
    {
      id: 'contrib_cod3d',
      name: 'Cod3d.',
      url: 'https://github.com/Cod3dDOT'
    }
  ];

  private onBackClick(): void {
    router.back();
  }

  private onRowClick(row: AboutRow): void {
    if (row.route) {
      router.pushUrl({ url: row.route })
        .catch((err: BusinessError) => {
          hilog.error(0x0000, TAG, `nav failed: ${err.message}`);
        });
    } else if (row.url) {
      hilog.info(0x0000, TAG, `external link tap: ${row.url}`);
    }
  }

  private onContributorClick(c: Contributor): void {
    hilog.info(0x0000, TAG, `contributor tap: ${c.name}`);
  }

  build() {
    Column() {
      // Top App Bar
      Row() {
        Image($r('app.media.ic_toolbar_back'))
          .width(24)
          .height(24)
          .fillColor($r('app.color.colorTextTitle'))
          .id('navigate_up')
          .accessibilityText('Back')
          .onClick(() => this.onBackClick());
        Text('About')
          .fontSize(20)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.colorTextTitle'))
          .margin({ left: 16 })
          .layoutWeight(1);
      }
      .width('100%')
      .height(56)
      .padding({ left: 16, right: 16 })
      .alignItems(VerticalAlign.Center);

      Scroll() {
        Column() {
          // App header
          Column() {
            Image($r('app.media.app_icon'))
              .width(96)
              .height(96)
              .margin({ top: 24 });
            Text('No Name Weather')
              .fontSize(22)
              .fontWeight(FontWeight.Medium)
              .fontColor($r('app.color.colorTextTitle'))
              .margin({ top: 12 });
            Text('Debug 258a4387')
              .fontSize(14)
              .fontColor($r('app.color.colorTextSubtitle'))
              .margin({ top: 4, bottom: 24 });
          }
          .width('100%')
          .alignItems(HorizontalAlign.Center);

          // About app section
          Text('About app')
            .fontSize(14)
            .fontWeight(FontWeight.Medium)
            .fontColor($r('app.color.primary'))
            .width('100%')
            .padding({ left: 24, right: 24, top: 16, bottom: 8 });

          ForEach(this.aboutRows, (row: AboutRow) => {
            this.AboutRowItem(row);
          }, (row: AboutRow) => row.id);

          // Contributors section
          Text('Contributors')
            .fontSize(14)
            .fontWeight(FontWeight.Medium)
            .fontColor($r('app.color.primary'))
            .width('100%')
            .padding({ left: 24, right: 24, top: 24, bottom: 8 });

          ForEach(this.contributors, (c: Contributor) => {
            this.ContributorItem(c);
          }, (c: Contributor) => c.id);

          Blank().height(32);
        }
        .width('100%');
      }
      .layoutWeight(1)
      .width('100%');
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.background'));
  }

  @Builder
  AboutRowItem(row: AboutRow) {
    Row() {
      Text(row.label)
        .fontSize(16)
        .fontColor($r('app.color.colorTextContent'))
        .layoutWeight(1);
    }
    .width('100%')
    .padding({ left: 24, right: 24, top: 14, bottom: 14 })
    .id(row.id)
    .accessibilityText(row.label)
    .onClick(() => this.onRowClick(row));
  }

  @Builder
  ContributorItem(c: Contributor) {
    Row() {
      Column() {
        Text(c.name)
          .fontSize(16)
          .fontColor($r('app.color.colorTextContent'))
          .width('100%');
        if (c.description !== undefined) {
          Text(c.description)
            .fontSize(13)
            .fontColor($r('app.color.colorTextSubtitle'))
            .width('100%')
            .margin({ top: 2 });
        }
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start);
    }
    .width('100%')
    .padding({ left: 24, right: 24, top: 12, bottom: 12 })
    .id(c.id)
    .accessibilityText(c.name)
    .onClick(() => this.onContributorClick(c));
  }
}
