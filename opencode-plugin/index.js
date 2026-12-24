import fs from "node:fs";
import os from "node:os";
import path from "node:path";

// Prompt text installed by install-opencode.sh:
//   ~/.config/opencode/opencode-purge/prompt.md
// or override with OPENCODE_PURGE_PROMPT=/path/to/prompt.md.
const MARKER = "# opencode-purge";

function resolvePromptPath() {
  if (process.env.OPENCODE_PURGE_PROMPT) return process.env.OPENCODE_PURGE_PROMPT;
  const configHome = process.env.XDG_CONFIG_HOME || path.join(os.homedir(), ".config");
  return path.join(configHome, "opencode", "opencode-purge", "prompt.md");
}

function readPrompt() {
  try {
    const text = fs.readFileSync(resolvePromptPath(), "utf8").trim();
    return text.length > 0 ? text : null;
  } catch {
    return null;
  }
}

function alreadyInjected(system) {
  return system.some((part) => {
    const text = typeof part === "string" ? part : part && typeof part.text === "string" ? part.text : "";
    return text.includes(MARKER) || text.includes("PRIME DIRECTIVE") && text.includes("Little Code Sauce");
  });
}

export default {
  id: "opencode-purge",
  setup: async (ctx) => {
    const prompt = readPrompt();
    if (!prompt) return;
    const wrapped = `${MARKER}\n${prompt}`;

    const inject = async (input) => {
      if (!input || !Array.isArray(input.system)) return;
      if (alreadyInjected(input.system)) return;
      input.system.push({ type: "text", text: wrapped });
    };

    for (const event of ["context", "compaction", "generate"]) {
      try {
        ctx.session.hook(event, inject);
      } catch {
        // Hook is optional on some OpenCode builds; context is always available.
      }
    }
  },
};
