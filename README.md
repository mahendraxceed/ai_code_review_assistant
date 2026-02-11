<div align="center">

# AI Code Review Assistant

**An intelligent, conversational code review platform**

[![Ruby](https://img.shields.io/badge/Ruby-3.3.1-red?logo=ruby&logoColor=white)](https://www.ruby-lang.org/)
[![Rails](https://img.shields.io/badge/Rails-8.0.4-red?logo=rubyonrails&logoColor=white)](https://rubyonrails.org/)
[![PostgreSQL](https://img.shields.io/badge/PostgreSQL-14+-336791?logo=postgresql&logoColor=white)](https://www.postgresql.org/)
[![Azure OpenAI](https://img.shields.io/badge/Azure_OpenAI-GPT--4o-0078D4?logo=microsoftazure&logoColor=white)](https://azure.microsoft.com/en-us/products/ai-services/openai-service)
[![LangChainrb](https://img.shields.io/badge/LangChainrb-0.19.5-green)](https://github.com/patterns-ai-core/langchainrb)
[![License](https://img.shields.io/badge/License-Proprietary-lightgrey)](#license)

Submit code in any language, receive structured AI-powered feedback with severity-rated issues,
then ask follow-up questions in a live chat — all driven by Azure OpenAI and delivered in real time.

</div>

---

<table>
<tr>
<td><img src="img.png" alt="Review List" /></td>
<td><img src="img_1.png" alt="Code Review" /></td>
<td><img src="img_2.png" alt="Chat" /></td>
</tr>
</table>

---

## Highlights

<table>
<tr>
<td width="50%" valign="top">

### Languages
> **12 languages supported**
>
> Ruby, Python, JavaScript, TypeScript, Go, Rust, Java, C#, PHP, Swift, Kotlin, SQL

### Scored Reviews
> **Quality score (1-10)** with findings categorized across five dimensions:
> Bugs, Security, Performance, Code Quality, Best Practices

</td>
<td width="50%" valign="top">

### Live Chat
> Ask the AI to **explain issues**, show fixes, or suggest alternatives — full conversational context preserved

### Real-Time Updates
> No page refresh — everything **streams live** via WebSockets (Turbo Streams)

### Zero Extra Infrastructure
> **PostgreSQL is the only dependency** — no Redis, no Sidekiq, no separate message broker

</td>
</tr>
</table>

```
Submit Code  ──>  AI Reviews It  ──>  Structured Feedback  ──>  Ask Follow-Up Questions
 (any language)      (GPT-4o)       (scored, categorized)        (conversational chat)
```

---

## Tech Stack

<table>
<tr>
<th align="left" width="25%">Layer</th>
<th align="left" width="25%">Technology</th>
<th align="left" width="15%">Version</th>
<th align="left" width="35%">Role</th>
</tr>

<tr><td colspan="4"><strong>Core</strong></td></tr>
<tr><td></td><td>Ruby on Rails</td><td><code>8.0.4</code></td><td>Full-stack web framework</td></tr>
<tr><td></td><td>PostgreSQL</td><td><code>14+</code></td><td>Primary database</td></tr>

<tr><td colspan="4"><strong>AI / LLM</strong></td></tr>
<tr><td></td><td>LangChainrb</td><td><code>0.19.5</code></td><td>AI orchestration framework</td></tr>
<tr><td></td><td>Azure OpenAI</td><td><code>GPT-4o</code></td><td>LLM provider</td></tr>
<tr><td></td><td>ruby-openai</td><td><code>8.3.0</code></td><td>OpenAI API client</td></tr>

<tr><td colspan="4"><strong>Frontend & Real-Time</strong></td></tr>
<tr><td></td><td>Hotwire</td><td>—</td><td>Turbo + Stimulus (SPA-like, no JS framework)</td></tr>
<tr><td></td><td>Turbo Streams</td><td>—</td><td>Real-time DOM updates over WebSockets</td></tr>
<tr><td></td><td>esbuild</td><td>—</td><td>JavaScript bundling</td></tr>
<tr><td></td><td>Propshaft</td><td>—</td><td>Asset pipeline</td></tr>

<tr><td colspan="4"><strong>Infrastructure</strong></td></tr>
<tr><td></td><td>Solid Queue</td><td>—</td><td>Background job processing (DB-backed)</td></tr>
<tr><td></td><td>Solid Cache</td><td>—</td><td>Database-backed caching</td></tr>
<tr><td></td><td>Solid Cable</td><td>—</td><td>WebSocket pub/sub (Action Cable adapter)</td></tr>
<tr><td></td><td>Puma</td><td>—</td><td>Web server</td></tr>
<tr><td></td><td>Kamal</td><td>—</td><td>Docker-based deployment</td></tr>
</table>

---

## Features in Detail

### 1. Structured AI Code Review

```
User submits code  ──>  Prompt Template + Few-Shot Examples  ──>  Azure OpenAI (GPT-4o)
                                                                         |
                    <────────────────────────────────────────────────────-┘
                    v
          StructuredOutputParser (JSON Schema Enforcement)
                    |
                    v
     ┌──────────────────────────────────────────┐
     |  { overall_score: 7,                     |
     |    summary: "Generally clean code...",   |
     |    bugs: [...],                          |
     |    security: [...],                      |
     |    performance: [...],                   |
     |    code_quality: [...],                  |
     |    best_practices: [...] }               |
     └──────────────────────────────────────────┘
```

- Each issue includes: **severity** (`critical` / `major` / `minor`), **line number**, **description**, **suggestion**
- Malformed JSON from the LLM is auto-corrected via `OutputFixingParser`
- Token usage (prompt + completion + total) tracked per review

### 2. Few-Shot Prompt Engineering

Language-specific YAML examples teach the AI what quality looks like:

```
app/prompts/examples/
├── ruby.yml         # N+1 queries, mass assignment, find_by vs where.first
├── python.yml       # SQL injection, hardcoded credentials, non-Pythonic patterns
├── javascript.yml   # XSS vulnerabilities, missing error handling, === vs ==
└── default.yml      # Generic fallback
```

> **Adding a new language or improving review quality requires zero code changes** — edit or add a YAML file.

### 3. Conversation Memory (Follow-Up Chat)

```
You:   "Can you explain the SQL injection issue in more detail?"
AI:    "The SQL injection on line 15 occurs because user input is
        interpolated directly into the query string..."

You:   "Show me the corrected version."
AI:    "Here's the fixed code using parameterized queries: ..."

You:   "Would using a scope be even better?"
AI:    "Yes! Here's a scope-based approach: ..."
```

- Powered by **`Langchain::Assistant`** — manages message history automatically
- Conversation history persisted in `messages` table and reloaded for each request
- Initial code + review seeded as first two messages when a review completes
- Chat suggestions appear as clickable pills for common questions

### 4. Real-Time UI

The review page uses a **two-column layout** with live updates:

```
┌──────────────────────────────────────────────────────────────────────┐
|  Review Title                       [ruby] [Completed] [8/10]       |
├─────────────────────────────────┬────────────────────────────────────┤
|                                 |                                    |
|  Submitted Code                 |  Follow-Up Chat                    |
|  ┌───────────────────────────┐  |  ┌──────────────────────────────┐  |
|  | def find_user(id)         |  |  | Explain the critical         |  |
|  |   User.where(id: id)     |  |  | issue              [Send]    |  |
|  |       .first             |  |  └──────────────────────────────┘  |
|  | end                       |  |                                    |
|  └───────────────────────────┘  |  ┌──────────────────────────────┐  |
|                                 |  | [You] Explain the critical   |  |
|  AI Feedback                    |  |  issue                        |  |
|  ┌───────────────────────────┐  |  |                               |  |
|  | 7/10 - Generally clean.. |  |  | [AI] The main issue is on    |  |
|  |                           |  |  |  line 2 where...             |  |
|  | Bugs & Errors (1)         |  |  └──────────────────────────────┘  |
|  | | minor | find_by...     |  |                                    |
|  |                           |  |  ┌──────────┐  ┌──────────────┐   |
|  | Security (1)              |  |  | Show fix |  | Security ?   |   |
|  | ...                       |  |  └──────────┘  └──────────────┘   |
|  └───────────────────────────┘  |                                    |
|           col-8                 |             col-4                  |
├─────────────────────────────────┴────────────────────────────────────┤
|  [Back to Reviews]   [New Review]                                    |
└──────────────────────────────────────────────────────────────────────┘
```

- **Left column** (`col-8`): Submitted code + AI feedback with scored issue cards
- **Right column** (`col-4`): Sticky chat panel that stays visible while scrolling
- Stacks to single column on screens < 1024px

---

## Architecture

```
┌──────────────────────────────────────────────────────────────────────┐
|                            Rails App                                 |
|                                                                      |
|  ┌───────────────────┐      ┌─────────────────────────────────────┐  |
|  | CodeReviews       |─────>| CodeReviewJob (Solid Queue)         |  |
|  | Controller        |      |                                     |  |
|  └───────────────────┘      |  ┌───────────────────────────────┐  |  |
|                              |  | CodeReviewService              |  |  |
|  ┌───────────────────┐      |  |  - Prompt Templates            |  |  |
|  | CodeReviewMessages |     |  |  - Few-Shot Examples            |  |  |
|  | Controller        |      |  |  - Structured Output Parser    |  |  |
|  └───────┬───────────┘      |  └──────────────┬────────────────┘  |  |
|          |                   └────────────────┬┘                   |  |
|          |                                    |                    |  |
|          v                                    v                    |  |
|  ┌───────────────────┐      ┌─────────────────────────────────┐   |  |
|  | ChatMessageJob    |      | Turbo::StreamsChannel            |   |  |
|  | (Solid Queue)     |      |  broadcast_update_to             |   |  |
|  |                   |      |   - #code_review_feedback        |   |  |
|  | ┌───────────────┐ |      |   - #header_meta                |   |  |
|  | | Assistant     | |      |   - #chat_panel                 |   |  |
|  | | Service       | |      └─────────────────────────────────┘   |  |
|  | | (LangChain    | |                                            |  |
|  | |  Assistant)   | |──────>  Azure OpenAI (GPT-4o)              |  |
|  | └───────────────┘ |                                            |  |
|  └───────────────────┘                                            |  |
└──────────────────────────────────────────────────────────────────────┘
          |                                  |
          └───────── PostgreSQL ─────────────┘
               (data + jobs + cache + cable)
```

### Request Flow

<details>
<summary><strong>Code Review Flow</strong></summary>

1. User submits code via the form &rarr; `CodeReviewsController#create`
2. `CodeReviewJob` runs in the background (Solid Queue)
3. `CodeReviewService` builds prompts (system + few-shot + user), calls Azure OpenAI via LangChain
4. Response parsed into structured JSON (with auto-fix on malformed output)
5. Conversation seeded &mdash; initial code + review saved as messages for future chat
6. Three Turbo Streams broadcast live: feedback, header badges, and chat panel

</details>

<details>
<summary><strong>Follow-Up Chat Flow</strong></summary>

1. User types a question &rarr; `CodeReviewMessagesController#create`
2. User message saved to DB and broadcast instantly via Turbo Stream
3. Typing indicator (animated dots) appears in the chat
4. `ChatMessageJob` initializes `CodeReviewAssistantService` with full conversation history
5. `Langchain::Assistant` generates a context-aware response
6. Reply saved to DB, typing indicator removed, AI response broadcast to chat

</details>

---

## Database Schema

<details>
<summary><strong><code>code_reviews</code></strong></summary>

| Column | Type | Description |
|--------|------|-------------|
| `title` | `string` | Review title (required) |
| `language` | `string` | Programming language (default: `ruby`) |
| `code` | `text` | Submitted code snippet (required) |
| `feedback` | `text` | Raw AI feedback text |
| `status` | `integer` | `0` pending &rarr; `1` processing &rarr; `2` completed &rarr; `3` failed |
| `structured_feedback` | `jsonb` | Parsed JSON: score, summary, categorized issues |
| `overall_score` | `integer` | Code quality score (1-10) |
| `prompt_tokens` | `integer` | LLM prompt token count |
| `completion_tokens` | `integer` | LLM completion token count |
| `total_tokens` | `integer` | Total token usage |

</details>

<details>
<summary><strong><code>messages</code></strong></summary>

| Column | Type | Description |
|--------|------|-------------|
| `code_review_id` | `bigint` | FK to `code_reviews` |
| `role` | `string` | `user`, `assistant`, or `system` |
| `content` | `text` | Message body |
| `prompt_tokens` | `integer` | Token usage (if tracked) |
| `completion_tokens` | `integer` | Token usage (if tracked) |
| `total_tokens` | `integer` | Token usage (if tracked) |

</details>

---

## Project Structure

```
app/
├── assets/stylesheets/
│   └── application.css                    # Custom CSS: grid, cards, chat, responsive
├── controllers/
│   ├── code_reviews_controller.rb         # index, show, new, create, retry
│   └── code_review_messages_controller.rb # Chat message creation + Turbo broadcast
├── javascript/controllers/
│   └── chat_controller.js                 # Stimulus: send, suggestions, auto-resize, scroll
├── jobs/
│   ├── code_review_job.rb                 # Background review + 3 Turbo Stream broadcasts
│   └── chat_message_job.rb               # Background chat response + Turbo Stream
├── models/
│   ├── code_review.rb                     # Status enum, has_many :messages
│   └── message.rb                         # belongs_to :code_review, role validation
├── prompts/
│   ├── code_review_prompt.rb              # Templates, JSON schema, few-shot builder
│   └── examples/                          # Language-specific YAML few-shot examples
│       ├── ruby.yml
│       ├── python.yml
│       ├── javascript.yml
│       └── default.yml
├── services/
│   ├── code_review_service.rb             # Review orchestration: prompt → LLM → parse → save
│   └── code_review_assistant_service.rb   # Chat: LangChain Assistant + conversation memory
└── views/
    ├── code_reviews/
    │   ├── show.html.erb                  # Two-column layout (col-8 + col-4)
    │   ├── _feedback.html.erb             # Score bar + categorized issue cards
    │   ├── _chat.html.erb                 # Chat UI with Stimulus + Turbo Streams
    │   ├── _chat_panel.html.erb           # Conditional: chat / waiting / failed state
    │   └── _header_meta.html.erb          # Status + score badges (broadcast target)
    └── code_review_messages/
        └── _message.html.erb              # Chat bubble (user right / AI left)

config/
├── initializers/langchain.rb              # Azure OpenAI LLM setup (LANGCHAIN_LLM constant)
└── routes.rb                              # RESTful routes + nested messages
```

---

## API Routes

| Method | Path | Action |
|:------:|------|--------|
| `GET` | `/` | List all reviews |
| `GET` | `/code_reviews/new` | New review form |
| `POST` | `/code_reviews` | Submit code for review |
| `GET` | `/code_reviews/:id` | View review + chat |
| `POST` | `/code_reviews/:id/retry` | Retry a failed review |
| `POST` | `/code_reviews/:id/messages` | Send a follow-up chat message |

---

## Getting Started

### Prerequisites

| Requirement | Version |
|-------------|---------|
| Ruby | `3.3.1+` |
| Node.js | `20.x` |
| Yarn | `1.x` or `4.x` |
| PostgreSQL | `14+` |

### 1. Clone & Install

```bash
git clone https://github.com/mahendraxceed/ai_code_review_assistant.git
cd ai_code_review_assistant
bin/setup
```

### 2. Configure Azure OpenAI

Create a `.env` file in the project root:

```env
AZURE_OPENAI_API_KEY=your-api-key
AZURE_OPENAI_ENDPOINT=https://your-resource.openai.azure.com
AZURE_OPENAI_DEPLOYMENT=your-deployment-name
AZURE_OPENAI_API_VERSION=2024-02-15-preview
```

> **Note:** `.env` is gitignored — never commit API keys.

### 3. Run

```bash
bin/dev
```

Visit **http://localhost:3000** — submit some code and watch the AI review it in real time.

---

## Design Decisions

| Decision | Rationale |
|----------|-----------|
| **PostgreSQL only** | Solid Queue, Solid Cache, and Solid Cable all use Postgres — zero external infrastructure beyond the database |
| **Custom CSS grid** | Lightweight `.row` / `.col-8` / `.col-4` system. Wide `1400px` container for reviews, `960px` for everything else. No framework bloat |
| **Background jobs for LLM** | AI calls take 3-15s. Solid Queue keeps the request cycle fast; Turbo Streams deliver results the moment they're ready |
| **Conversation seeding** | When a review completes, initial code + AI feedback are saved as the first two messages. The LangChain Assistant gets full context for follow-ups |
| **Partial-based broadcasts** | Each live section has its own partial and target ID. `broadcast_update_to` swaps inner HTML while preserving the wrapper |
| **YAML few-shot examples** | Review quality is improved by editing YAML files, not code. Easy to add new languages or refine existing examples |

---

## Testing

```bash
bin/rails test          # Unit and integration tests
bin/rails test:system   # System tests (requires Chrome)
```

---

## License

This project is proprietary. All rights reserved.
