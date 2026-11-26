// A tiny app. It picks a random order for our team.
const _ = require("lodash");
const config = require("./config");

const team = ["Alice", "Bob", "Charlie"];

console.log("Region:", config.region);
console.log("Presentation order:", _.shuffle(team));
