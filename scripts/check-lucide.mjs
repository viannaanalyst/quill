// Regra do AGENTS.md: ícones Lucide são importados um a um
// (`lucide-react/icons/inbox`), nunca do pacote raiz `"lucide-react"`,
// que puxa todos os ícones para o bundle. Rode com `npm run lint`.
import { execFileSync } from "node:child_process";
import { existsSync, readFileSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

const root = join(dirname(fileURLToPath(import.meta.url)), "..");
const files = execFileSync("git", ["ls-files", "-z", "--cached", "--others", "--exclude-standard"], {
  cwd: root,
  encoding: "utf8",
}).split("\0").filter((f) => /\.(tsx?|jsx?|mjs|cjs|mts|cts)$/.test(f) && f !== "scripts/check-lucide.mjs" && existsSync(join(root, f))); // ignora apagado e ainda não staged

// from "lucide-react" | import "lucide-react" | import("lucide-react") | require("lucide-react")
const root_import = /(?:\bfrom\s*|\bimport\s*\(?\s*|\brequire\s*\(\s*)(["'`])lucide-react\1/g;
const problems = [];
for (const file of files) {
  const text = readFileSync(join(root, file), "utf8");
  for (const m of text.matchAll(root_import)) {
    const line = text.slice(0, m.index).split("\n").length;
    problems.push(`${file}:${line}: importa de "lucide-react"; use um ícone por vez (ex.: "lucide-react/icons/inbox")`);
  }
}
if (problems.length) {
  console.error(problems.join("\n") + `\n\n${problems.length} violação(ões) da regra de ícones Lucide.`);
  process.exit(1);
}
console.log("check-lucide: ok");
