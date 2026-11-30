'use strict';

const fs = require('fs');

const tokenPattern = () => /[A-Za-z0-9]+/g;

// Independent Node.js implementation of the poly-wordfreq specification.
function countTokens(text) {
  const counts = new Map();
  for (const match of text.match(tokenPattern()) || []) {
    const token = match.toLowerCase();
    counts.set(token, (counts.get(token) || 0) + 1);
  }
  return counts;
}

function ranked(counts, top = 0) {
  const items = [...counts.entries()].sort((a, b) => {
    if (a[1] !== b[1]) return b[1] - a[1];
    return a[0] < b[0] ? -1 : a[0] > b[0] ? 1 : 0;
  });
  return top > 0 ? items.slice(0, top) : items;
}

function formatText(counts, top = 0) {
  return ranked(counts, top).map(([word, count]) => `${word}\t${count}\n`).join('');
}

function formatJSON(counts, top = 0) {
  return `${JSON.stringify(ranked(counts, top))}\n`;
}

function main(argv) {
  let top = 0;
  let asJson = false;
  const paths = [];

  for (let index = 0; index < argv.length; index += 1) {
    const arg = argv[index];
    if (arg === '--json') {
      asJson = true;
    } else if (arg === '--top') {
      const value = argv[++index];
      if (value === undefined || !/^\d+$/.test(value)) {
        process.stderr.write('error: --top needs a non-negative integer\n');
        return 2;
      }
      top = Number(value);
    } else if (arg === '--help') {
      process.stdout.write('usage: node wordfreq.js [--top N] [--json] [FILE ...]\n');
      return 0;
    } else if (arg.startsWith('-')) {
      process.stderr.write(`error: unknown option ${arg}\n`);
      return 2;
    } else {
      paths.push(arg);
    }
  }

  let text;
  try {
    text = paths.length === 0
      ? fs.readFileSync(0, 'utf8')
      : paths.map((path) => fs.readFileSync(path, 'utf8')).join('');
  } catch (err) {
    process.stderr.write(`error: ${err.message}\n`);
    return 2;
  }

  const counts = countTokens(text);
  process.stdout.write(asJson ? formatJSON(counts, top) : formatText(counts, top));
  return 0;
}

module.exports = { countTokens, ranked, formatText, formatJSON, main };

if (require.main === module) {
  process.exitCode = main(process.argv.slice(2));
}
