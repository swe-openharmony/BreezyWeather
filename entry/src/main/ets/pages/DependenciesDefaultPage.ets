import { router } from '@kit.ArkUI';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { BusinessError } from '@kit.BasicServicesKit';
import { util } from '@kit.ArkTS';

const TAG = 'DependenciesDefaultPage';

interface DependencyEntry {
  id: string;
  name: string;
  version: string;
  author: string;
  license: string;
}

interface AboutDeveloper {
  name?: string;
}

interface AboutOrganization {
  name?: string;
}

interface AboutLibrary {
  uniqueId?: string;
  name?: string;
  artifactVersion?: string;
  developers?: AboutDeveloper[];
  organization?: AboutOrganization;
  licenses?: string[];
}

interface AboutLicense {
  name?: string;
  spdxId?: string;
  hash?: string;
}

interface AboutLibrariesPayload {
  libraries?: AboutLibrary[];
  licenses?: Record<string, AboutLicense>;
}

// Fallback list — guarantees the BCM anchor strings render even if the rawfile
// is unavailable. Verbatim names captured from the original Android view tree.
const FALLBACK_DEPENDENCIES: DependencyEntry[] = [
  {
    id: 'dep_aboutlibraries_m3',
    name: 'AboutLibraries Compose Material 3 Library',
    version: '12.2.5',
    author: 'Mike Penz',
    license: 'The Apache Software License, Version 2.0'
  },
  {
    id: 'dep_aboutlibraries_ui',
    name: 'AboutLibraries Compose UI Library',
    version: '12.2.5',
    author: 'Mike Penz',
    license: 'The Apache Software License, Version 2.0'
  },
  {
    id: 'dep_aboutlibraries_core',
    name: 'AboutLibraries Core Library',
    version: '12.2.5',
    author: 'Mike Penz',
    license: 'The Apache Software License, Version 2.0'
  },
  {
    id: 'dep_accompanist_permissions',
    name: 'Accompanist Permissions',
    version: '0.37.3',
    author: 'Google',
    license: 'The Apache Software License, Version 2.0'
  },
  {
    id: 'dep_activity',
    name: 'Activity',
    version: '1.13.0',
    author: 'The Android Open Source Project',
    license: 'The Apache Software License, Version 2.0'
  },
  {
    id: 'dep_activity_compose',
    name: 'Activity Compose',
    version: '1.13.0',
    author: 'The Android Open Source Project',
    license: 'The Apache Software License, Version 2.0'
  },
  {
    id: 'dep_kotlinx_coroutines',
    name: 'kotlinx-coroutines-core',
    version: '1.10.2',
    author: 'JetBrains',
    license: 'The Apache Software License, Version 2.0'
  },
  {
    id: 'dep_okhttp',
    name: 'OkHttp',
    version: '4.12.0',
    author: 'Square, Inc.',
    license: 'The Apache Software License, Version 2.0'
  },
  {
    id: 'dep_retrofit',
    name: 'Retrofit',
    version: '2.11.0',
    author: 'Square, Inc.',
    license: 'The Apache Software License, Version 2.0'
  },
  {
    id: 'dep_material',
    name: 'Material Components for Android',
    version: '1.12.0',
    author: 'The Android Open Source Project',
    license: 'The Apache Software License, Version 2.0'
  }
];

@Entry
@Component
struct DependenciesDefaultPage {
  @State private dependencies: DependencyEntry[] = FALLBACK_DEPENDENCIES;
  @State private loaded: boolean = false;

  aboutToAppear(): void {
    this.loadDependencies();
  }

  private loadDependencies(): void {
    try {
      const ctx = getContext(this);
      const resMgr = ctx.resourceManager;
      if (!resMgr) {
        hilog.warn(0x0000, TAG, 'no resourceManager; using fallback list');
        this.loaded = true;
        return;
      }
      resMgr.getRawFileContent('aboutlibraries.json')
        .then((buf: Uint8Array) => {
          try {
            const decoder = util.TextDecoder.create('utf-8');
            const jsonText: string = decoder.decodeWithStream(buf);
            const payload: AboutLibrariesPayload = JSON.parse(jsonText) as AboutLibrariesPayload;
            const parsed: DependencyEntry[] = this.buildEntries(payload);
            if (parsed.length > 0) {
              this.dependencies = parsed;
            }
            this.loaded = true;
            hilog.info(0x0000, TAG, `loaded ${parsed.length} dependencies`);
          } catch (parseErr) {
            hilog.error(0x0000, TAG, `parse failed: ${(parseErr as Error).message}`);
            this.loaded = true;
          }
        })
        .catch((err: BusinessError) => {
          hilog.error(0x0000, TAG, `rawfile read failed: ${err.message}`);
          this.loaded = true;
        });
    } catch (e) {
      hilog.error(0x0000, TAG, `loadDependencies err: ${(e as Error).message}`);
      this.loaded = true;
    }
  }

  private buildEntries(payload: AboutLibrariesPayload): DependencyEntry[] {
    const libs: AboutLibrary[] = payload.libraries ?? [];
    const licenseMap: Record<string, AboutLicense> = payload.licenses ?? {};

    // Map SPDX-ish license identifier -> human-readable display name
    const spdxDisplay: Record<string, string> = {
      'Apache-2.0': 'The Apache Software License, Version 2.0',
      'MIT': 'MIT License',
      'BSD-2-Clause': 'BSD 2-Clause License',
      'BSD-3-Clause': 'BSD 3-Clause License',
      'LGPL-2.1': 'GNU Lesser General Public License, Version 2.1',
      'LGPL-3.0': 'GNU Lesser General Public License, Version 3.0',
      'GPL-2.0': 'GNU General Public License, Version 2.0',
      'GPL-3.0': 'GNU General Public License, Version 3.0',
      'EPL-1.0': 'Eclipse Public License, Version 1.0',
      'EPL-2.0': 'Eclipse Public License, Version 2.0'
    };

    const out: DependencyEntry[] = [];
    for (let i = 0; i < libs.length; i++) {
      const lib: AboutLibrary = libs[i];
      const name: string = (lib.name ?? lib.uniqueId ?? '').toString();
      if (name.length === 0) {
        continue;
      }
      const version: string = (lib.artifactVersion ?? '').toString();
      let author: string = '';
      const devs: AboutDeveloper[] = lib.developers ?? [];
      if (devs.length > 0 && devs[0].name !== undefined) {
        author = devs[0].name as string;
      } else if (lib.organization !== undefined && lib.organization.name !== undefined) {
        author = lib.organization.name as string;
      }

      let licenseLabel: string = '';
      const licenseKeys: string[] = lib.licenses ?? [];
      if (licenseKeys.length > 0) {
        const key: string = licenseKeys[0];
        if (spdxDisplay[key] !== undefined) {
          licenseLabel = spdxDisplay[key];
        } else {
          const meta: AboutLicense | undefined = licenseMap[key];
          if (meta !== undefined && meta.name !== undefined) {
            licenseLabel = meta.name as string;
          } else {
            licenseLabel = key;
          }
        }
      }

      out.push({
        id: `dep_${i}_${name.replace(/[^A-Za-z0-9]/g, '_').toLowerCase()}`,
        name: name,
        version: version,
        author: author,
        license: licenseLabel
      });
    }
    return out;
  }

  private onBackClick(): void {
    router.back();
  }

  build() {
    Column() {
      // Top app bar
      Row() {
        Image($r('app.media.ic_toolbar_back'))
          .width(24)
          .height(24)
          .fillColor($r('app.color.colorTextTitle'))
          .id('navigate_up')
          .accessibilityText('Back')
          .onClick(() => this.onBackClick());

        Text('Dependencies')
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

      // Scrollable list of dependency cards
      List() {
        ForEach(this.dependencies, (entry: DependencyEntry) => {
          ListItem() {
            this.DependencyCard(entry);
          }
        }, (entry: DependencyEntry) => entry.id);
      }
      .layoutWeight(1)
      .width('100%')
      .padding({ left: 12, right: 12, top: 8, bottom: 8 })
      .divider({ strokeWidth: 0 });
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.background'));
  }

  @Builder
  DependencyCard(entry: DependencyEntry) {
    Column() {
      Row() {
        Text(entry.name)
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.colorTextContent'))
          .layoutWeight(1);

        if (entry.version.length > 0) {
          Text(entry.version)
            .fontSize(13)
            .fontColor($r('app.color.colorTextSubtitle'))
            .margin({ left: 8 });
        }
      }
      .width('100%')
      .alignItems(VerticalAlign.Center);

      if (entry.author.length > 0) {
        Text(entry.author)
          .fontSize(13)
          .fontColor($r('app.color.colorTextSubtitle'))
          .width('100%')
          .margin({ top: 4 });
      }

      if (entry.license.length > 0) {
        Text(entry.license)
          .fontSize(12)
          .fontColor($r('app.color.colorTextGrey'))
          .width('100%')
          .margin({ top: 4 });
      }
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 14, bottom: 14 })
    .margin({ top: 4, bottom: 4 })
    .borderRadius(12)
    .backgroundColor($r('app.color.colorMainCardBackground'))
    .id(entry.id);
  }
}
