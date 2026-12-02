import { ProfileRepository, UpdateProfileInput } from '../repositories/profile.repository';

export class ProfileService {
  constructor(private readonly profileRepository: ProfileRepository) {}

  public getProfile(userId: string) {
    return this.profileRepository.getProfile(userId);
  }

  public updateProfile(userId: string, input: UpdateProfileInput) {
    return this.profileRepository.updateProfile(userId, input);
  }

  public deleteUserData(userId: string) {
    return this.profileRepository.deleteUserData(userId);
  }
}
