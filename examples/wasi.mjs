// Runs a program that was built for WASI: node examples/wasi.mjs hello.wasm
import { readFile } from "node:fs/promises";
import { WASI } from "node:wasi";

const wasi = new WASI({ version: "preview1" });
const program = await WebAssembly.compile(await readFile(process.argv[2]));
// Node 18, which Ubuntu 24.04 has, doesn't know `getImportObject` yet.
process.exitCode = wasi.start(await WebAssembly.instantiate(program, { wasi_snapshot_preview1: wasi.wasiImport }));
