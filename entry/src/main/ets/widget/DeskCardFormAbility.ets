import { formBindingData, FormExtensionAbility, formInfo, formProvider } from '@kit.FormKit';
import { Want } from '@kit.AbilityKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { GlobalState } from '../viewmodel/GlobalState';
import { Quest, QuestStatus } from '../model/TaskModel';

const TAG = 'DeskCardFormAbility';

interface CardData {
  petName: string;
  petMood: number;
  petHunger: number;
  taskList: string;
  reputation: number;
  dailyStreak: number;
  onboardingStage: number;
  gold: number;
}

interface FormEvent {
  type: string;
}

export default class DeskCardFormAbility extends FormExtensionAbility {
  private globalState: GlobalState = GlobalState.getInstance();
  private updateTimer: number = 0;

  onAddForm(want: Want): formBindingData.FormBindingData {
    hilog.info(0x0000, TAG, 'onAddForm');

    const data = this.buildCardData();
    return formBindingData.createFormBindingData(data);
  }

  onCastToNormalForm(formId: string): void {
    hilog.info(0x0000, TAG, `onCastToNormalForm: ${formId}`);
  }

  onUpdateForm(formId: string): void {
    hilog.info(0x0000, TAG, `onUpdateForm: ${formId}`);

    const data = this.buildCardData();
    const formData = formBindingData.createFormBindingData(data);

    formProvider.updateForm(formId, formData).then(() => {
      hilog.info(0x0000, TAG, 'Form updated successfully');
    }).catch((err: Error) => {
      hilog.error(0x0000, TAG, `Form update failed: ${err.message}`);
    });
  }

  onChangeFormVisibility(newStatus: Record<string, number>): void {
    hilog.info(0x0000, TAG, `onChangeFormVisibility: ${JSON.stringify(newStatus)}`);
  }

  onFormEvent(formId: string, message: string): void {
    hilog.info(0x0000, TAG, `onFormEvent: formId=${formId}, message=${message}`);

    try {
      const event: FormEvent = JSON.parse(message) as FormEvent;
      if (event.type === 'task_completed') {
        this.onUpdateForm(formId);
      }
    } catch (err) {
      hilog.error(0x0000, TAG, `Parse event failed: ${err}`);
    }
  }

  onRemoveForm(formId: string): void {
    hilog.info(0x0000, TAG, `onRemoveForm: ${formId}`);
    if (this.updateTimer) {
      clearInterval(this.updateTimer);
    }
  }

  onAcquireFormState(want: Want): formInfo.FormState {
    return formInfo.FormState.READY;
  }

  private buildCardData(): CardData {
    const pet = this.globalState.pet;
    const tasks = this.globalState.tasks
      .filter((t: Quest) => t.status !== QuestStatus.DONE && t.status !== QuestStatus.ABANDONED)
      .sort((a: Quest, b: Quest) => {
        const pOrder: Record<string, number> = { 'HELL': 0, 'HIGH': 1, 'NORMAL': 2 };
        const pa: number = pOrder[a.priority] ?? 3;
        const pb: number = pOrder[b.priority] ?? 3;
        return pa - pb;
      })
      .slice(0, 4);

    const cardData: CardData = {
      petName: pet.name,
      petMood: pet.mood,
      petHunger: pet.hunger,
      taskList: JSON.stringify(tasks),
      reputation: this.globalState.reputation,
      dailyStreak: this.globalState.dailyStreak,
      onboardingStage: this.globalState.onboardingStage,
      gold: this.globalState.gold
    };
    return cardData;
  }
}