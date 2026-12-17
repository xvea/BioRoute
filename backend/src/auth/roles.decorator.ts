import { SetMetadata } from '@nestjs/common';

export const ROLES_KEY = 'roles';
export const Roles = (...roles: Array<'REGIONAL_ADMIN' | 'sumber' | 'pengolah'>) =>
  SetMetadata(ROLES_KEY, roles);
