import { ArgumentMetadata, Injectable, PipeTransform } from '@nestjs/common';

const SCRIPT_TAG_REGEX = /<script\b[^<]*(?:(?!<\/script>)<[^<]*)*<\/script>/gi;
const NULL_BYTE_REGEX = /\0/g;

export function sanitizeValue(value: unknown): unknown {
  if (typeof value === 'string') {
    return value.replace(NULL_BYTE_REGEX, '').replace(SCRIPT_TAG_REGEX, '').trim();
  }
  if (Array.isArray(value)) {
    return value.map((item) => sanitizeValue(item));
  }
  if (value !== null && typeof value === 'object' && !(value instanceof Date)) {
    const sanitized: Record<string, unknown> = {};
    for (const [key, val] of Object.entries(value as Record<string, unknown>)) {
      // Do not trim/modify password fields beyond removing null bytes
      if (key === 'password' || key === 'kataSandi') {
        sanitized[key] = typeof val === 'string' ? val.replace(NULL_BYTE_REGEX, '') : val;
      } else {
        sanitized[key] = sanitizeValue(val);
      }
    }
    return sanitized;
  }
  return value;
}

@Injectable()
export class SanitizePipe implements PipeTransform {
  transform(value: unknown, metadata: ArgumentMetadata): unknown {
    if (metadata.type === 'body' || metadata.type === 'query' || metadata.type === 'param') {
      return sanitizeValue(value);
    }
    return value;
  }
}
