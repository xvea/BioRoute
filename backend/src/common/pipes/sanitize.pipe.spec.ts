import { describe, expect, it } from 'vitest';
import { SanitizePipe, sanitizeValue } from './sanitize.pipe.js';

describe('SanitizePipe', () => {
  const pipe = new SanitizePipe();

  it('trims strings and strips script tags and null bytes', () => {
    const result = sanitizeValue('  Halo <script>alert(1)</script> Dunia\0  ');
    expect(result).toBe('Halo  Dunia');
  });

  it('sanitizes nested objects and arrays while preserving password spacing', () => {
    const input = {
      nama: '  Pasar Wage  ',
      password: '  rahasia123\0  ',
      tags: ['  organik ', '<script>x</script>basah'],
    };

    const output = pipe.transform(input, { type: 'body' });
    expect(output).toEqual({
      nama: 'Pasar Wage',
      password: '  rahasia123  ',
      tags: ['organik', 'basah'],
    });
  });

  it('ignores custom metadata types', () => {
    const raw = '  unchanged  ';
    expect(pipe.transform(raw, { type: 'custom' })).toBe(raw);
  });
});
