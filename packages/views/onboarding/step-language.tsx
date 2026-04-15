"use client";

import { Button } from "@multica/ui/components/ui/button";
import { Card, CardContent } from "@multica/ui/components/ui/card";
import { useTranslation } from "@multica/core/i18n";
import { LOCALES, type Locale } from "@multica/core/i18n";

export function StepLanguage({ onNext }: { onNext: () => void }) {
  const { t, locale, setLocale } = useTranslation();

  const handleSelect = (value: Locale) => {
    setLocale(value);
  };

  return (
    <div className="flex w-full max-w-md flex-col items-center gap-8">
      <div className="text-center">
        <h1 className="text-3xl font-semibold tracking-tight">
          {t.onboarding.languageTitle}
        </h1>
        <p className="mt-2 text-muted-foreground">
          {t.onboarding.languageSubtitle}
        </p>
      </div>

      <Card className="w-full">
        <CardContent className="space-y-2 pt-6">
          {LOCALES.map((opt) => {
            const selected = locale === opt.value;
            return (
              <button
                key={opt.value}
                type="button"
                onClick={() => handleSelect(opt.value)}
                className={`flex w-full items-center justify-between rounded-lg border px-4 py-3 text-left transition-colors ${
                  selected
                    ? "border-primary bg-primary/5"
                    : "border-border hover:bg-muted"
                }`}
              >
                <div>
                  <div className="font-medium">{opt.nativeLabel}</div>
                  <div className="text-xs text-muted-foreground">
                    {opt.label}
                  </div>
                </div>
                {selected && (
                  <span className="text-xs font-semibold text-primary">✓</span>
                )}
              </button>
            );
          })}
        </CardContent>
      </Card>

      <Button className="w-full" size="lg" onClick={onNext}>
        {t.common.continue}
      </Button>
    </div>
  );
}
