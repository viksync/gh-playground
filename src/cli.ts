#!/usr/bin/env node
import { slugify } from "./slugify.ts";
import { countWords } from "./wordcount.ts";

const [command, ...rest] = process.argv.slice(2);
const text = rest.join(" ");

switch (command) {
  case "slug":
    console.log(slugify(text));
    break;
  case "count":
    console.log(countWords(text));
    break;
  default:
    console.error("Usage: textkit <slug|count> <text>");
    process.exit(1);
}
