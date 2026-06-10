const express = require("express");
const router = express.Router();
const validator = require("../middleware/validator");
const { translate } = require("../controllers/translate.controller");

router.post("/translate", validator, translate);

module.exports = router;
