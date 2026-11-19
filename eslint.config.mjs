import nextPlugin from "@next/eslint-plugin-next";
import { defineConfig } from "eslint/config";
import reactHooks from "eslint-plugin-react-hooks";
import tseslint from "typescript-eslint";

export default defineConfig({
  files: ["src/**/*.{js,jsx,ts,tsx}"],
  extends: [
    nextPlugin.configs["core-web-vitals"],
    reactHooks.configs.flat.recommended,
    tseslint.configs.recommended,
  ],
});
