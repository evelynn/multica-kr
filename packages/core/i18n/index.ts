export type { Locale, Dict } from "./types";
export { LOCALES, DEFAULT_LOCALE } from "./types";
export { LocaleProvider, useTranslation } from "./provider";
export {
  createLocaleStore,
  registerLocaleStore,
  getLocaleStore,
  getEffectiveAiLocale,
} from "./store";
export type { LocaleStore, AiLocale } from "./store";
