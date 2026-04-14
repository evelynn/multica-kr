package daemon

import (
	"fmt"
	"os"
	"strings"
)

// BuildPrompt constructs the task prompt for an agent CLI.
// Keep this minimal — detailed instructions live in CLAUDE.md / AGENTS.md
// injected by execenv.InjectRuntimeConfig.
func BuildPrompt(task Task) string {
	var body string
	switch {
	case task.ChatSessionID != "":
		body = buildChatPrompt(task)
	case task.TriggerCommentID != "":
		body = buildCommentPrompt(task)
	default:
		body = buildDefaultPrompt(task)
	}
	if directive := languageDirective(task.Locale); directive != "" {
		body += "\n" + directive + "\n"
	}
	return body
}

// resolveLocale returns the effective locale, falling back to the daemon
// environment when a per-task locale is not provided. This lets self-hosters
// pin a default AI language without modifying the API request flow.
func resolveLocale(taskLocale string) string {
	if taskLocale != "" {
		return taskLocale
	}
	return os.Getenv("MULTICA_AI_LOCALE")
}

// languageDirective returns a one-line system-prompt addendum instructing the
// agent to reply in the given locale. Returns "" for empty/unknown values so
// existing English-only behavior is preserved when nothing is set.
func languageDirective(taskLocale string) string {
	switch resolveLocale(taskLocale) {
	case "ko":
		return "[LANGUAGE] 사용자 응답, 댓글, 커밋 메시지 등 사용자에게 보여지는 모든 자연어는 한국어로 작성하세요. 코드와 식별자는 영어를 유지하세요."
	case "en":
		return "[LANGUAGE] Respond to the user in English. Keep code and identifiers in English."
	default:
		return ""
	}
}

func buildDefaultPrompt(task Task) string {
	var b strings.Builder
	b.WriteString("You are running as a local coding agent for a Multica workspace.\n\n")
	fmt.Fprintf(&b, "Your assigned issue ID is: %s\n\n", task.IssueID)
	fmt.Fprintf(&b, "Start by running `multica issue get %s --output json` to understand your task, then complete it.\n", task.IssueID)
	return b.String()
}

// buildCommentPrompt constructs a prompt for comment-triggered tasks.
// The triggering comment content is embedded directly so the agent cannot
// miss it, even when stale output files exist in a reused workdir.
func buildCommentPrompt(task Task) string {
	var b strings.Builder
	b.WriteString("You are running as a local coding agent for a Multica workspace.\n\n")
	fmt.Fprintf(&b, "Your assigned issue ID is: %s\n\n", task.IssueID)
	if task.TriggerCommentContent != "" {
		b.WriteString("[NEW COMMENT] A user just left a new comment that triggered this task. You MUST respond to THIS comment, not any previous ones:\n\n")
		fmt.Fprintf(&b, "> %s\n\n", task.TriggerCommentContent)
	}
	fmt.Fprintf(&b, "Start by running `multica issue get %s --output json` to understand your task, then complete it.\n", task.IssueID)
	return b.String()
}

// buildChatPrompt constructs a prompt for interactive chat tasks.
func buildChatPrompt(task Task) string {
	var b strings.Builder
	b.WriteString("You are running as a chat assistant for a Multica workspace.\n")
	b.WriteString("A user is chatting with you directly. Respond to their message.\n\n")
	fmt.Fprintf(&b, "User message:\n%s\n", task.ChatMessage)
	return b.String()
}
