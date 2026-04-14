"use client";

import { Check } from "lucide-react";
import { useTranslation, LOCALES, type Locale } from "@multica/core/i18n";
import { getLocaleStore, type AiLocale } from "@multica/core/i18n";
import { useEffect, useState } from "react";
import { cn } from "@multica/ui/lib/utils";

const AI_OPTIONS: { value: AiLocale; labelKey: "aiLanguageMatchUi" | "aiLanguageKorean" | "aiLanguageEnglish" }[] = [
  { value: "match", labelKey: "aiLanguageMatchUi" },
  { value: "ko", labelKey: "aiLanguageKorean" },
  { value: "en", labelKey: "aiLanguageEnglish" },
];

export function LanguageTab() {
  const { t, locale, setLocale } = useTranslation();
  const store = getLocaleStore();

  // Local mirror of the AI locale so this component re-renders on change.
  // We can't call useTranslation for AI locale because it isn't part of the
  // translation context — it's a separate setting on the same store.
  const [aiLocale, setAiLocaleState] = useState<AiLocale>(
    () => store?.getState().aiLocale ?? "match",
  );
  useEffect(() => {
    if (!store) return;
    return store.subscribe((s) => setAiLocaleState(s.aiLocale));
  }, [store]);

  const handleSetLocale = (l: Locale) => {
    setLocale(l);
  };

  const handleSetAiLocale = (l: AiLocale) => {
    store?.getState().setAiLocale(l);
  };

  return (
    <div className="space-y-10">
      <section className="space-y-4">
        <div>
          <h2 className="text-sm font-semibold">{t.settings.languageSectionTitle}</h2>
          <p className="text-sm text-muted-foreground mt-1">
            {t.settings.languageSectionDescription}
          </p>
        </div>
        <div className="flex flex-col gap-2 max-w-sm" role="radiogroup" aria-label={t.settings.language}>
          {LOCALES.map((opt) => {
            const active = locale === opt.value;
            return (
              <button
                key={opt.value}
                role="radio"
                aria-checked={active}
                onClick={() => handleSetLocale(opt.value)}
                className={cn(
                  "flex items-center justify-between rounded-md border px-3 py-2.5 text-left text-sm transition-colors",
                  active
                    ? "border-brand bg-brand/5"
                    : "border-border hover:bg-muted",
                )}
              >
                <span className="flex flex-col">
                  <span className="font-medium">{opt.nativeLabel}</span>
                  <span className="text-xs text-muted-foreground">{opt.label}</span>
                </span>
                {active && <Check className="h-4 w-4 text-brand" />}
              </button>
            );
          })}
        </div>
      </section>

      <section className="space-y-4">
        <div>
          <h2 className="text-sm font-semibold">{t.settings.aiLanguageTitle}</h2>
          <p className="text-sm text-muted-foreground mt-1">
            {t.settings.aiLanguageDescription}
          </p>
        </div>
        <div className="flex flex-col gap-2 max-w-sm" role="radiogroup" aria-label={t.settings.aiLanguageTitle}>
          {AI_OPTIONS.map((opt) => {
            const active = aiLocale === opt.value;
            return (
              <button
                key={opt.value}
                role="radio"
                aria-checked={active}
                onClick={() => handleSetAiLocale(opt.value)}
                className={cn(
                  "flex items-center justify-between rounded-md border px-3 py-2.5 text-left text-sm transition-colors",
                  active
                    ? "border-brand bg-brand/5"
                    : "border-border hover:bg-muted",
                )}
              >
                <span className="font-medium">{t.settings[opt.labelKey]}</span>
                {active && <Check className="h-4 w-4 text-brand" />}
              </button>
            );
          })}
        </div>
      </section>
    </div>
  );
}
