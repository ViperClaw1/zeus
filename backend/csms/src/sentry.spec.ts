import assert from 'node:assert/strict';
import { test } from 'node:test';
import { throttle } from './sentry.ts';

test('throttle: the same error once per window, other errors pass', () => {
  let t = 0;
  const repeat = throttle(1000, () => t);
  assert.equal(repeat('steve down'), false);
  assert.equal(repeat('steve down'), true);
  assert.equal(repeat('redis down'), false);
  t = 1000;
  assert.equal(repeat('steve down'), false);
});
