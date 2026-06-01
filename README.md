## Salesforce Subscription & Membership Management System

This repo is an SFDX project that implements a subscription business model (Netflix / SaaS-style) using custom objects, Flows, and optional Apex for edge cases.

### What you get
- **Data model**: `Plan__c`, `Subscription__c`, `Payment__c`, `Invoice__c` (+ `Account`, `Contact`)
- **Automation (Flow)**: end date calculation, renewal/expiry, 3-day reminders, account lifecycle updates
- **Business logic**: discount/promo handling, upgrade/downgrade scheduling, trial support
- **Security**: permission sets for Admin / Support / Finance, plus role metadata
- **Reporting**: starter report + dashboard metadata (and step-by-step build notes)
- **Docs**: schema diagram + flow step-by-step diagrams

### Quick start (scratch org)
1. Install Salesforce CLI and authenticate.
2. Create and open a scratch org:

```bash
sfdx org create scratch -f config/project-scratch-def.json -a SubMgmt -d 7
sfdx org open -o SubMgmt
```

3. Push metadata:

```bash
sfdx project deploy start -o SubMgmt
```

4. Assign permissions:
   - Admin: `SubMgmt_Admin`
   - Support: `SubMgmt_Support`
   - Finance: `SubMgmt_Finance`

```bash
sfdx org assign permset -n SubMgmt_Admin -o SubMgmt
```

5. Load sample data (optional):

```bash
sfdx data tree import -p data/sample-data-plan-subscription.json -o SubMgmt
```

### Docs
- Object schema: `docs/schema.md`
- Flow diagrams: `docs/flows.md`
- Setup guide (detailed): `docs/setup.md`

#### View docs as a web page (local)
Run a local web server from the repo root:

```bash
npx --yes http-server docs -p 3000
```

Then open `http://localhost:3000` in your browser.

