"use client";

import { createContext, useContext, useEffect, useMemo, useState } from "react";
import type { LocaleStore } from "./store";
import { ko } from "./ko";
import { en } from "./en";
import type { Dict, Locale } from "./types";

const dictionaries: Record<Locale, Dict> = { ko, en };

interface LocaleContextValue {
  locale: Locale;
  setLocale: (l: Locale) => void;
  t: Dict;
}

const LocaleContext = createContext<LocaleContextValue | null>(null);

export function LocaleProvider({
  store,
  children,
}: {
  store: LocaleStore;
  children: React.ReactNode;
}) {
  // Read the initial locale synchronously from the store. Subsequent updates
  // arrive via store subscription so cross-tab/store changes flow through too.
  const [locale, setLocaleState] = useState<Locale>(() => store.getState().locale);

  useEffect(() => {
    const unsub = store.subscribe((s) => setLocaleState(s.locale));
    return unsub;
  }, [store]);

  const value = useMemo<LocaleContextValue>(
    () => ({
      locale,
      setLocale: (l) => store.getState().setLocale(l),
      t: dictionaries[locale],
    }),
    [locale, store],
  );

  return <LocaleContext.Provider value={value}>{children}</LocaleContext.Provider>;
}

/** Access translations and current locale. */
export function useTranslation() {
  const ctx = useContext(LocaleContext);
  if (!ctx) {
    // Fallback to English when used outside a provider — keeps tests and
    // isolated stories (which don't mount CoreProvider) rendering with
    // stable, ASCII labels.
    return {
      locale: "en" as Locale,
      setLocale: () => {},
      t: dictionaries.en,
    };
  }
  return ctx;
}
