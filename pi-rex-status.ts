import type { ExtensionAPI } from "@earendil-works/pi-coding-agent";

function emitStatus(state: string, msg: string) {
  const b64 = Buffer.from(msg.replace(/[\x00-\x1f\x7f]/g, " ").slice(0, 200), "utf8").toString("base64");
  process.stdout.write(`\x1b]7501;state=${state}:app=b-rex:msg=${b64}\x1b\\`);
}

export default function (pi: ExtensionAPI) {
  const label = process.env.BREX_LABEL || "pi";
  pi.on("agent_start", async () => { emitStatus("working", `${label} working`); });
  pi.on("agent_end", async () => { emitStatus("done", `${label} done`); });
}
