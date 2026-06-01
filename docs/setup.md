## Step-by-step setup instructions

### Prereqs
- Salesforce CLI installed
- A Dev Hub enabled (for scratch orgs) or a sandbox/dev org

### 1) Create org + deploy metadata

```bash
sfdx org create scratch -f config/project-scratch-def.json -a SubMgmt -d 7
sfdx project deploy start -o SubMgmt
```

### 2) Assign permissions

```bash
sfdx org assign permset -n SubMgmt_Admin -o SubMgmt
```

Use these permission sets depending on persona:
- `SubMgmt_Admin`
- `SubMgmt_Support`
- `SubMgmt_Finance`

### 3) Load sample data (optional)

```bash
sfdx data tree import -p data/sample-data-plan-subscription.json -o SubMgmt
```

### 4) Schedule the daily subscription job

This job covers:
- 3‑day reminders
- auto-renew (create `Invoice__c` + `Payment__c`, extend subscription)
- expirations when not renewed
- upgrade/downgrade plan changes on the effective date

Run this once in Execute Anonymous:

```apex
String cron = '0 0 6 * * ?'; // 6:00 AM daily
System.schedule('SubMgmt Daily Subscription Job', cron, new SubscriptionDailyJob());
```

### 5) Dashboards / reports (build notes)

Metadata for reports/dashboards varies heavily by org features and folder IDs, so the project provides “build recipes” below.

#### Monthly Revenue
- **Report type**: Payments (`Payment__c`)
- **Filter**: `Status__c = Paid`, `Payment_Date__c = Current and Previous FY` (or your desired range)
- **Group Rows**: Calendar Month on `Payment_Date__c`
- **Summaries**: Sum of `Amount__c`

#### Active Subscriptions
- **Report type**: Subscriptions (`Subscription__c`)
- **Filter**: `Status__c = Active`
- **Chart**: Row count

#### Churn Rate
- **Report type**: Subscriptions (`Subscription__c`)
- **Filters**:
  - Cancelled: `Status__c = Cancelled`
  - Expired: `Status__c = Expired`
- **Chart**: Count by `Churn_Reason__c`
- **Churn rate formula (example)**:
  - \( churn\ rate = \frac{cancelled + expired}{active + trial + cancelled + expired} \)
  - Implement via dashboard-level metrics or a custom snapshot.

#### Top Plans
- **Report type**: Subscriptions with Plan (custom report type recommended)
- **Group Rows**: `Plan__c`
- **Chart**: Count of subscriptions, sum of payments (if using joined report)

### 6) How discount logic works
- `Subscription__c.Discount_Percent__c` is applied at renewal time:
  - `Amount = Plan.Price * (1 - Discount%)`
- `Promo_Code__c` is stored for reporting/auditing; you can extend logic by adding a `Promo__c` object later.

### 7) Upgrade / downgrade logic
- Set:
  - `Next_Plan__c`
  - `Change_Effective_Date__c`
- The daily job applies the plan change on that date and re-derives the end date from the new plan.

### 8) Trial handling
- If `Plan__c.Is_Trial_Plan__c = true`, the subscription trigger sets:
  - `Is_Trial__c = true`
  - `Trial_End_Date__c = Start_Date__c + Trial_Duration__c`

