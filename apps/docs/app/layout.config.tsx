import type { BaseLayoutProps } from "fumadocs-ui/layouts/shared";
import { BookOpen, Terminal, Rocket, Code } from "lucide-react";

export const baseOptions: BaseLayoutProps = {
  nav: {
    title: (
      <span className="font-semibold text-base">Multica 문서</span>
    ),
  },
  links: [
    {
      text: "문서",
      url: "/docs",
      active: "nested-url",
    },
    {
      text: "GitHub",
      url: "https://github.com/evelynn/multica-kr",
    },
    {
      text: "Cloud",
      url: "https://multica.ai",
    },
  ],
};
