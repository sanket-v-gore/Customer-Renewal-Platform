## Automation “Flow diagrams” (step-by-step)

These diagrams describe the intended Flow automation. In this repo the same runtime behavior is implemented in Apex (`SubscriptionTrigger`, `SubscriptionDailyJob`) so the system works in any org without hand-building Flows.

### 1) Subscription end-date calculation (record-triggered, before-save)

```mermaid
flowchart TD
  A[Subscription__c created or updated] --> B{Plan__c present?}
  B -- No --> Z[Do nothing]
  B -- Yes --> C{Start_Date__c present?}
  C -- No --> Z
  C -- Yes --> D[Get Plan.Duration__c]
  D --> E[End_Date__c = Start_Date__c + Duration__c days]
  E --> F{Plan.Is_Trial_Plan__c = true?}
  F -- Yes --> G[Is_Trial__c = true; Trial_End_Date__c = Start_Date__c + Trial_Duration__c]
  F -- No --> H[Is_Trial__c = false; Trial_End_Date__c = null]
  G --> I[Save]
  H --> I[Save]
```

### 2) 3-day reminder email (scheduled path / daily schedule)

```mermaid
flowchart TD
  A[Daily schedule] --> B[Find subscriptions where End_Date__c = TODAY()+3 and Status in Active/Trial/At Risk]
  B --> C[Determine recipient (Account owner or primary contact)]
  C --> D[Send reminder email]
```

### 3) Auto-renew or expire (scheduled path / daily schedule)

```mermaid
flowchart TD
  A[Daily schedule] --> B[Find subscriptions where End_Date__c = TODAY()]
  B --> C{Auto_Renew__c = true?}
  C -- Yes --> D[Calculate amount = Plan.Price * (1 - Discount%)]
  D --> E[Create Invoice__c (optional)]
  E --> F[Create Payment__c linked to Subscription (and Invoice)]
  F --> G[Extend End_Date__c by Plan.Duration__c days; Status = Active]
  C -- No --> H[If End_Date__c < TODAY() => Status = Expired]
```

### 4) Account lifecycle stage updates (record-triggered on Subscription__c)

```mermaid
flowchart TD
  A[Subscription__c created/updated] --> B[Collect all subscriptions for Account]
  B --> C{Any Active?}
  C -- Yes --> D{End_Date within 7 days?}
  D -- Yes --> E[Account.Lifecycle_Stage__c = At Risk]
  D -- No --> F[Account.Lifecycle_Stage__c = Active]
  C -- No --> G{Any Trial?}
  G -- Yes --> H[Account.Lifecycle_Stage__c = Trial]
  G -- No --> I{Only Cancelled/Expired?}
  I -- Yes --> J[Account.Lifecycle_Stage__c = Churned]
  I -- No --> K[Account.Lifecycle_Stage__c = Lead]
```

