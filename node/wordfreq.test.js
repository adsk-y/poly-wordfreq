'use strict';

const test = require('node:test');
const assert = require('node:assert/strict');
const wf = require('./wordfreq');

test('simple pins exact output', () => {
  const counts = wf.countTokens('Hello hello, WORLD! hello 42 42\n');
  assert.equal(wf.formatText(counts), 'hello\t3\n42\t2\nworld\t1\n');
  assert.equal(wf.formatJSON(counts), '[["hello",3],["42",2],["world",1]]\n');
});

test('ties are sorted alphabetically', () => {
  const counts = wf.countTokens('b a a c b c d\n');
  assert.equal(wf.formatText(counts), 'a\t2\nb\t2\nc\t2\nd\t1\n');
});

test('non-ASCII bytes are separators', () => {
  const counts = wf.countTokens('café naïve 日本語 café\n');
  assert.equal(wf.formatText(counts), 'caf\t2\nna\t1\nve\t1\n');
});

test('top limit', () => {
  const counts = wf.countTokens('b a a c b c d\n');
  assert.equal(wf.formatText(counts, 2), 'a\t2\nb\t2\n');
  assert.equal(wf.formatJSON(counts, 2), '[["a",2],["b",2]]\n');
});

test('empty input', () => {
  assert.equal(wf.formatText(wf.countTokens('')), '');
  assert.equal(wf.formatJSON(wf.countTokens('')), '[]\n');
});
