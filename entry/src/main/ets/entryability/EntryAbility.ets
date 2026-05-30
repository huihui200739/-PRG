import { UIAbility, Want, AbilityConstant } from '@kit.AbilityKit';
import { window } from '@kit.ArkUI';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { DatabaseHelper } from '../data/DatabaseHelper';
import { GlobalState } from '../viewmodel/GlobalState';

const TAG = 'EntryAbility';

export default class EntryAbility extends UIAbility {
  private dbHelper: DatabaseHelper | null = null;

  onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    hilog.info(0x0000, TAG, 'Ability onCreate');

    // 初始化数据库并注入到 GlobalState
    this.dbHelper = DatabaseHelper.getInstance(this.context);
    GlobalState.getInstance().setDatabaseHelper(this.dbHelper);

    // 检查 deep link 参数 — 处理 Widget 逾期点击直接进入 Boss 战
    if (launchParam.launchReason === AbilityConstant.LaunchReason.START_ABILITY) {
      const redirectPage = want.parameters?.redirectPage as string;
      if (redirectPage === 'BossBattle') {
        AppStorage.setOrCreate('launchBossBattle', true);
        AppStorage.setOrCreate('bossTaskId', want.parameters?.taskId as string ?? '');
      }
    }
  }

  onDestroy(): void {
    hilog.info(0x0000, TAG, 'Ability onDestroy');
    this.dbHelper?.close();
  }

  onWindowStageCreate(windowStage: window.WindowStage): void {
    hilog.info(0x0000, TAG, 'Ability onWindowStageCreate');

    windowStage.loadContent('pages/Index', (err) => {
      if (err.code) {
        hilog.error(0x0000, TAG, `Failed to load the content. Cause: ${JSON.stringify(err)}`);
        return;
      }
      hilog.info(0x0000, TAG, 'Succeeded in loading the content.');
    });

    // 设置全屏沉浸式
    windowStage.getMainWindow().then((mainWindow) => {
      mainWindow.setWindowSystemBarEnable(['status', 'navigation']);
      mainWindow.setWindowSystemBarProperties({
        statusBarColor: '#00000000',
        navigationBarColor: '#00000000',
        isStatusBarLightIcon: false,
        isNavigationBarLightIcon: false
      });
    }).catch((err: Error) => {
      hilog.error(0x0000, TAG, `Get main window failed: ${err.message}`);
    });
  }

  onWindowStageDestroy(): void {
    hilog.info(0x0000, TAG, 'Ability onWindowStageDestroy');
  }

  onForeground(): void {
    hilog.info(0x0000, TAG, 'Ability onForeground');
  }

  onBackground(): void {
    hilog.info(0x0000, TAG, 'Ability onBackground');
  }
}
