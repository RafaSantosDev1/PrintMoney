import {
  PreferenceRepository,
  UpdatePreferencesInput,
} from '../repositories/preference.repository';

export class PreferenceService {
  constructor(private readonly preferenceRepository: PreferenceRepository) {}

  public getPreferences(userId: string) {
    return this.preferenceRepository.getPreferences(userId);
  }

  public updatePreferences(userId: string, input: UpdatePreferencesInput) {
    return this.preferenceRepository.updatePreferences(userId, input);
  }
}
