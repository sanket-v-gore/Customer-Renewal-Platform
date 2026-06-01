trigger SubscriptionTrigger on Subscription__c (before insert, before update, after insert, after update) {
    if (Trigger.isBefore) {
        Set<Id> planIds = new Set<Id>();
        for (Subscription__c s : Trigger.new) {
            if (s.Plan__c != null) planIds.add(s.Plan__c);
        }
        Map<Id, Plan__c> plansById = planIds.isEmpty()
            ? new Map<Id, Plan__c>()
            : new Map<Id, Plan__c>([
                SELECT Id, Duration__c, Price__c, Is_Trial_Plan__c, Trial_Duration__c
                FROM Plan__c
                WHERE Id IN :planIds
            ]);

        List<Subscription__c> toDerive = new List<Subscription__c>();
        for (Integer i = 0; i < Trigger.new.size(); i++) {
            Subscription__c n = Trigger.new[i];
            Subscription__c o = Trigger.isInsert ? null : Trigger.old[i];

            Boolean planChanged = (Trigger.isUpdate && n.Plan__c != o.Plan__c);
            Boolean startChanged = (Trigger.isUpdate && n.Start_Date__c != o.Start_Date__c);

            if (Trigger.isInsert || planChanged || startChanged) {
                if (planChanged || startChanged) {
                    n.End_Date__c = null;
                }
                toDerive.add(n);
            }

            if (Trigger.isInsert && n.Status__c == null) {
                n.Status__c = 'Trial';
            }
        }

        if (!toDerive.isEmpty()) {
            SubscriptionService.applyDerivedFields(toDerive, plansById);
        }
    }

    if (Trigger.isAfter) {
        Set<Id> accountIds = new Set<Id>();
        for (Subscription__c s : Trigger.new) {
            if (s.Account__c != null) accountIds.add(s.Account__c);
        }
        if (!accountIds.isEmpty()) {
            System.enqueueJob(new SubscriptionLifecycleUpdater(accountIds));
        }

        Set<Id> healthIds = new Set<Id>();
        if (Trigger.isInsert) {
            healthIds.addAll(Trigger.newMap.keySet());
        } else {
            for (Integer i = 0; i < Trigger.new.size(); i++) {
                Subscription__c n = Trigger.new[i];
                Subscription__c o = Trigger.old[i];
                if (
                    n.Plan__c != o.Plan__c ||
                    n.Start_Date__c != o.Start_Date__c ||
                    n.End_Date__c != o.End_Date__c ||
                    n.Status__c != o.Status__c ||
                    n.Auto_Renew__c != o.Auto_Renew__c ||
                    n.Account__c != o.Account__c
                ) {
                    healthIds.add(n.Id);
                }
            }
        }
        if (!healthIds.isEmpty()) {
            System.enqueueJob(new SubscriptionHealthEvaluator(healthIds));
        }
    }
}

