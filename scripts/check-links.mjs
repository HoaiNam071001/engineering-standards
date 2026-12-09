// Kiểm tra link tương đối trong mọi file .md đã track. Dùng: node scripts/check-links.mjs
import { execSync } from 'node:child_process';
import { existsSync, readFileSync } from 'node:fs';
import { dirname, join } from 'node:path';

const IGNORE = new Set(['NNNN-xxx.md']); // placeholder trong mẫu ADR
const files = execSync('git ls-files', { encoding: 'utf8' }).split('\n').filter((f) => f.endsWith('.md'));
let broken = 0;
for (const f of files) {
  const text = readFileSync(f, 'utf8');
  for (const m of text.matchAll(/\]\(([^)#\s]+)(#[^)]*)?\)/g)) {
    const link = m[1];
    if (/^(https?|mailto):/.test(link) || IGNORE.has(link)) continue;
    if (!existsSync(join(dirname(f), link))) {
      console.error(`${f}: link hỏng -> ${link}`);
      broken++;
    }
  }
}
console.log(broken ? `${broken} link hỏng` : `OK (${files.length} file)`);
process.exit(broken ? 1 : 0);
