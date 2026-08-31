const test = require("node:test");
const assert = require("node:assert/strict");
const validate = require("../middleware/validator");

function invoke(body) {
  const response = {
    statusCode: 200,
    status(code) { this.statusCode = code; return this; },
    json(payload) { this.payload = payload; return this; },
  };
  let nextCalled = false;
  validate({ body }, response, () => { nextCalled = true; });
  return { response, nextCalled };
}

test("accepte un bloc valide", () => {
  const result = invoke({
    blocks: [{ id: "1", text: "Hello", bbox: { x: 0, y: 0, width: 10, height: 5 } }],
    source: "en",
    target: "fr",
  });
  assert.equal(result.nextCalled, true);
});

test("refuse une hauteur négative", () => {
  const result = invoke({
    blocks: [{ id: "1", text: "Hello", bbox: { x: 0, y: 0, width: 10, height: -1 } }],
  });
  assert.equal(result.response.statusCode, 400);
});

test("refuse les identifiants dupliqués", () => {
  const block = { id: "1", text: "Hello", bbox: { x: 0, y: 0, width: 10, height: 5 } };
  const result = invoke({ blocks: [block, { ...block }] });
  assert.equal(result.response.statusCode, 400);
});

test("accepte les langues choisies par l'utilisateur", () => {
  const result = invoke({
    blocks: [{ id: "1", text: "Hola", bbox: { x: 0, y: 0, width: 10, height: 5 } }],
    source: "es",
    target: "en",
  });
  assert.equal(result.nextCalled, true);
});
