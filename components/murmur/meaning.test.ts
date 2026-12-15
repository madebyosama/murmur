import {expect, test} from 'vitest';
import {intentMeaning} from './meaning';

// D3: each intent is its own hue; a shared kind would make two intents look the same.
test('every intent has a distinct kind', () => {
  const kinds = Object.values(intentMeaning).map((m) => m.kind);
  expect(new Set(kinds).size).toBe(kinds.length);
});
