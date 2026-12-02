import { PersonInput, PersonRepository } from '../repositories/person.repository';
import { BadRequestError, NotFoundError } from '../utils/app-error';

export class PersonService {
  constructor(private readonly personRepository: PersonRepository) {}

  public listPersons(userId: string) {
    return this.personRepository.listByUser(userId);
  }

  public createPerson(userId: string, input: PersonInput) {
    return this.personRepository.create(userId, input);
  }

  public async updatePerson(userId: string, id: string, input: PersonInput) {
    const updated = await this.personRepository.update(userId, id, input);
    if (!updated) {
      throw new NotFoundError('Person not found.');
    }
    return updated;
  }

  public async deletePerson(userId: string, id: string): Promise<void> {
    const count = await this.personRepository.countByUser(userId);
    if (count <= 1) {
      throw new BadRequestError(
        'At least one person must remain in the financial profile.',
      );
    }

    const deleted = await this.personRepository.delete(userId, id);
    if (!deleted) {
      throw new NotFoundError('Person not found.');
    }
  }
}
