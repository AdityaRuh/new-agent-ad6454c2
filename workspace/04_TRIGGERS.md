# Step 4 of 5 — Triggers

## Active Triggers

### trigger-1 — User prompt requesting a system design for a product idea

| Field       | Value                              |
|-------------|------------------------------------|
| **Type**    | event                     |
| **Status**  | enabled                   |
| **Channel** | web_app |

**Sample User Queries This Trigger Handles:**

- "Design system for a food delivery app"
- "How should I architect a realtime chat app?"

---

### trigger-2 — Requirement changes that alter scale, reliability, latency, or budget

| Field       | Value                              |
|-------------|------------------------------------|
| **Type**    | event                     |
| **Status**  | enabled                   |
| **Channel** | web_app |

**Sample User Queries This Trigger Handles:**

- "Scale from 1k to 1M users"
- "Cut infra cost by 50% without losing reliability"

---

### trigger-3 — New repository or pull request analysis request

| Field       | Value                              |
|-------------|------------------------------------|
| **Type**    | event                     |
| **Status**  | enabled                   |
| **Channel** | github |

**Sample User Queries This Trigger Handles:**

- "Review this repo and suggest architecture improvements"

---

### trigger-4 — Weekly optimization pass for active design sessions

| Field       | Value                              |
|-------------|------------------------------------|
| **Type**    | schedule                     |
| **Status**  | enabled                   |
| **Channel** | web_app |
| **Frequency**   | Every Monday at 09:00 UTC                       |
| **Cron**        | `0 9 * * 1`                        |

