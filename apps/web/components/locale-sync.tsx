"use client";

import { useEffect } from "react";

/**
 * Reads the locale cookie on the client and updates <html lang>.
 * This avoids calling cookies() in the root Server Component layout,
 * which would mark the entire app as dynamic and disable the Router Cache.
 */
export function LocaleSync() {
  useEffect(() => {
    // Landing page locale (legacy: en/zh).
    const landingMatch = document.cookie.match(/(?:^|;\s*)multica-locale=(\w+)/);
    const landingLocale = landingMatch?.[1];
    if (landingLocale === "zh") {
      document.documentElement.lang = "zh";
      return;
    }
    // App locale (multica_locale) — Korean is the default for this build.
    const appMatch = document.cookie.match(/(?:^|;\s*)multica_locale=(\w+)/);
    const appLocale = appMatch?.[1] ?? "ko";
    document.documentElement.lang = appLocale;
  }, []);

  return null;
}
