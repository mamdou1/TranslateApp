const test = require("node:test");
const assert = require("node:assert/strict");
const { cleanOcrText, cleanBlocks } = require("../utils/textCleaner");

test("nettoie les artefacts OCR courants", () => {
  assert.equal(cleanOcrText("  whe-\nre   are | you?  "), "where are you?");
});

test("retire les blocs devenus vides", () => {
  assert.deepEqual(cleanBlocks([{ id: "1", text: "   " }]), []);
});
