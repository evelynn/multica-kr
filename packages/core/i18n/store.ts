import { create } from "zustand";
import type { StorageAdapter } from "../types/storage";
import { DEFAULT_LOCALE, type Locale } from "./types";

const LOCALE_KEY = "multica_locale";
const AI_LOCALE_KEY = "multica_ai_locale";

/** AI agent language. `match` mirrors the UI locale; `ko`/`en` pin a value. */
export type AiLocale = "match" | Locale;

interface LocaleState {
  locale: Locale;
  aiLocale: AiLocale;
  setLocale: (l: Locale) => void;
  setAiLocale: (l: AiLocale) => void;
  /** Resolve the effective AI locale (applying `match`). */
  effectiveAiLocale: () => Locale;
}

export type LocaleStore = ReturnType<typeof createLocaleStore>;

function isLocale(v: string | null | undefined): v is Locale {
  return v === "ko" || v === "en";
}

function isAiLocale(v: string | null | undefined): v is AiLocale {
  return v === "match" || v === "ko" || v === "en";
}

export function createLocaleStore(storage: StorageAdapter) {
  const stored = storage.getItem(LOCALE_KEY);
  const storedAi = storage.getItem(AI_LOCALE_KEY);
  return create<LocaleState>((set, get) => ({
    locale: isLocale(stored) ? stored : DEFAULT_LOCALE,
    aiLocale: isAiLocale(storedAi) ? storedAi : "match",
    setLocale: (l) => {
      storage.setItem(LOCALE_KEY, l);
      // Mirror to a cookie too, so SSR can pick up the locale on first paint.
      if (typeof document !== "undefined") {
        const oneYear = 60 * 60 * 24 * 365;
        document.cookie = `${LOCALE_KEY}=${l}; path=/; max-age=${oneYear}; SameSite=Lax`;
      }
      set({ locale: l });
    },
    setAiLocale: (l) => {
      storage.setItem(AI_LOCALE_KEY, l);
      set({ aiLocale: l });
    },
    effectiveAiLocale: () => {
      const { aiLocale, locale } = get();
      return aiLocale === "match" ? locale : aiLocale;
    },
  }));
}

// Module-level singleton — registered by the platform layer so other modules
// (e.g. chat/issue mutations that send messages to agents) can read the
// current AI locale without a React hook.
let storeInstance: LocaleStore | null = null;

export function registerLocaleStore(s: LocaleStore) {
  storeInstance = s;
}

export function getLocaleStore(): LocaleStore | null {
  return storeInstance;
}

/** Read the effective AI locale outside of React. Falls back to default. */
export function getEffectiveAiLocale(): Locale {
  if (!storeInstance) return DEFAULT_LOCALE;
  return storeInstance.getState().effectiveAiLocale();
}
