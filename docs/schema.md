## Object schema (ERD)

```mermaid
erDiagram
  Account ||--o{ Subscription__c : "has"
  Plan__c ||--o{ Subscription__c : "selected by"
  Subscription__c ||--o{ Payment__c : "paid by"
  Subscription__c ||--o{ Invoice__c : "billed by"
  Account ||--o{ Invoice__c : "has"
  Invoice__c ||--o{ Payment__c : "settled by"

  Account {
    Picklist Lifecycle_Stage__c
  }

  Plan__c {
    Text Name
    Currency Price__c
    Number Duration__c
    LongTextArea Features__c
    Checkbox Active__c
    Checkbox Is_Trial_Plan__c
    Number Trial_Duration__c
  }

  Subscription__c {
    MasterDetail Account__c
    Lookup Plan__c
    Date Start_Date__c
    Date End_Date__c
    Picklist Status__c
    Checkbox Auto_Renew__c
    Picklist Churn_Reason__c
    Percent Discount_Percent__c
    Text Promo_Code__c
    Lookup Next_Plan__c
    Date Change_Effective_Date__c
    Checkbox Is_Trial__c
    Date Trial_End_Date__c
  }

  Payment__c {
    MasterDetail Subscription__c
    Currency Amount__c
    Date Payment_Date__c
    Picklist Status__c
    Lookup Invoice__c
  }

  Invoice__c {
    Lookup Account__c
    Lookup Subscription__c
    Date Invoice_Date__c
    Date Due_Date__c
    Currency Total_Amount__c
    Picklist Status__c
  }
```

