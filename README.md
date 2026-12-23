# n8n AI Inbox & Support Triage Agent

Self-hosted **n8n + OpenAI + PostgreSQL** triage agent that ingests incoming emails, strips quoted reply threads and signatures, classifies intent (`sales`, `support`, `billing`, `spam`) with urgency scoring, extracts structured entities (invoice/order IDs, company), logs tickets to Postgres, routes to the right Slack channel, and prepares a **human-in-the-loop draft reply**.

## Business Outcome
- Cuts manual inbox sorting from hours/day to near-zero
- Prevents missed billing or high-urgency support emails
- Keeps a human in the loop (`status = 'awaiting_review'`) so AI never sends unapproved customer replies
- Cleanly separates webhook ingestion so you can plug in Gmail Trigger, Outlook, or Zendesk in one node swap

## Architecture

```mermaid
flowchart LR
  A["Webhook / Gmail Trigger"] --> B["Code: Clean Thread & Signatures"]
  B --> C["OpenAI: Classify, Extract & Draft"]
  C --> D["Code: Validate JSON Schema"]
  D --> E["Postgres: Log Ticket"]
  D --> F{"Switch: Intent"}
  F -->|sales| G["Slack: #sales-inbound"]
  F -->|billing| H["Slack: #billing-ops"]
  F -->|support| I["Slack: #support-triage"]
  F -->|spam| J["Archive Only"]
```

## Quick Start

```bash
cp .env.example .env
docker compose up -d
```

1. Open n8n at `http://localhost:5678`.
2. Import `workflows/inbox-triage-agent.json`.
3. Configure your **OpenAI API** and **PostgreSQL** credentials inside n8n.
4. Activate the workflow. (Optionally swap the Webhook trigger with the built-in **Gmail Trigger** and add a **Gmail Create Draft** node after the Switch.)

## Test With Sample Payload

```bash
curl -X POST http://localhost:5678/webhook/inbox-triage \
  -H "Content-Type: application/json" \
  -d '{
    "message_id": "msg_demo_001",
    "from": "Alex Rivera <alex@northstar.co>",
    "subject": "Duplicate charge on invoice INV-4821",
    "body": "Hi team, we were billed twice for INV-4821 this morning. Can someone check and refund the duplicate?\n\nOn Tue, Support wrote:\n> Thanks for joining!"
  }'
```

## Example Classified Output

```json
{
  "message_id": "msg_demo_001",
  "sender_email": "alex@northstar.co",
  "intent": "billing",
  "urgency": "high",
  "confidence": 0.96,
  "summary": "Customer reports duplicate charge on invoice INV-4821 and requests a refund.",
  "extracted_entities": {
    "invoice_id": "INV-4821"
  },
  "draft_reply": "Hi Alex, thanks for flagging this—I'm checking invoice INV-4821 right now and will confirm the refund status shortly.",
  "status": "awaiting_review"
}
```

## Repository Structure
- `workflows/inbox-triage-agent.json` — Main triage, extraction, logging, and routing workflow
- `sql/init.sql` — PostgreSQL schema with intent/urgency constraints and indexes
- `docker-compose.yml` — Self-hosted n8n + PostgreSQL stack
- `.env.example` — Environment variable template
