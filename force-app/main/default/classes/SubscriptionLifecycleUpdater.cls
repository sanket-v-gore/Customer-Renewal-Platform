public with sharing class SubscriptionLifecycleUpdater implements Queueable {
    private Set<Id> accountIds;

    public SubscriptionLifecycleUpdater(Set<Id> accountIds) {
        this.accountIds = accountIds == null ? new Set<Id>() : accountIds;
    }

    public void execute(QueueableContext context) {
        if (accountIds.isEmpty()) return;

        List<Subscription__c> subs = [
            SELECT Id, Account__c, Status__c, End_Date__c, Start_Date__c, Is_Trial__c, Trial_End_Date__c
            FROM Subscription__c
            WHERE Account__c IN :accountIds
        ];

        Map<Id, List<Subscription__c>> subsByAccount = new Map<Id, List<Subscription__c>>();
        for (Subscription__c s : subs) {
            if (!subsByAccount.containsKey(s.Account__c)) {
                subsByAccount.put(s.Account__c, new List<Subscription__c>());
            }
            subsByAccount.get(s.Account__c).add(s);
        }

        Date today = Date.today();
        List<Account> toUpdate = new List<Account>();

        for (Account a : [SELECT Id, Lifecycle_Stage__c FROM Account WHERE Id IN :accountIds]) {
            List<Subscription__c> aSubs = subsByAccount.get(a.Id);

            String stage = 'Lead';
            if (aSubs != null && !aSubs.isEmpty()) {
                Boolean hasActive = false;
                Boolean hasTrial = false;
                Boolean atRisk = false;
                Boolean hasCancelledOrExpiredOnly = true;

                for (Subscription__c s : aSubs) {
                    if (s.Status__c == 'Active') {
                        hasActive = true;
                        hasCancelledOrExpiredOnly = false;
                        if (s.End_Date__c != null && s.End_Date__c <= today.addDays(7)) {
                            atRisk = true;
                        }
                    } else if (s.Status__c == 'Trial') {
                        hasTrial = true;
                        hasCancelledOrExpiredOnly = false;
                        if (s.Trial_End_Date__c != null && s.Trial_End_Date__c <= today.addDays(3)) {
                            atRisk = true;
                        }
                    } else if (s.Status__c == 'At_Risk') {
                        atRisk = true;
                        hasCancelledOrExpiredOnly = false;
                    } else if (s.Status__c == 'Cancelled' || s.Status__c == 'Expired') {
                        // keep hasCancelledOrExpiredOnly = true unless we see active/trial
                    } else {
                        hasCancelledOrExpiredOnly = false;
                    }
                }

                if (hasActive && atRisk) stage = 'At_Risk';
                else if (hasActive) stage = 'Active';
                else if (hasTrial && atRisk) stage = 'At_Risk';
                else if (hasTrial) stage = 'Trial';
                else if (hasCancelledOrExpiredOnly) stage = 'Churned';
            }

            if (a.Lifecycle_Stage__c != stage) {
                toUpdate.add(new Account(Id = a.Id, Lifecycle_Stage__c = stage));
            }
        }

        if (!toUpdate.isEmpty()) {
            update toUpdate;
        }
    }
}

