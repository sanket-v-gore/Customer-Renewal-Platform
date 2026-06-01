@IsTest
private class SubscriptionHealthTest {
    @IsTest
    static void healthRecalculatesAfterInsertViaQueueable() {
        Account a = new Account(Name = 'HealthCo');
        insert a;

        Plan__c p = new Plan__c(Name = 'PlanH', Price__c = 99, Duration__c = 30, Active__c = true);
        insert p;

        Subscription__c s = new Subscription__c(
            Account__c = a.Id,
            Plan__c = p.Id,
            Start_Date__c = Date.today(),
            Status__c = 'Active',
            Auto_Renew__c = false,
            End_Date__c = Date.today().addDays(5)
        );

        Test.startTest();
        insert s;
        Test.stopTest();

        Subscription__c updated = [
            SELECT Health_Score__c, Churn_Risk__c, Retention_Offer__c, Last_Risk_Reason__c
            FROM Subscription__c
            WHERE Id = :s.Id
        ];
        System.assertNotEquals(null, updated.Health_Score__c, 'Health score should be populated');
        System.assertEquals('High', updated.Churn_Risk__c, 'Ending soon + auto renew off should be high risk');
        System.assert(!String.isBlank(updated.Retention_Offer__c), 'Offer text should be populated');
    }

    @IsTest
    static void overdueInvoiceLowersScore() {
        Account a = new Account(Name = 'InvCo');
        insert a;

        Plan__c p = new Plan__c(Name = 'PlanI', Price__c = 50, Duration__c = 30, Active__c = true);
        insert p;

        Subscription__c s = new Subscription__c(
            Account__c = a.Id,
            Plan__c = p.Id,
            Start_Date__c = Date.today().addDays(-10),
            Status__c = 'Active',
            Auto_Renew__c = true,
            End_Date__c = Date.today().addDays(20)
        );
        insert s;

        insert new Invoice__c(
            Subscription__c = s.Id,
            Account__c = a.Id,
            Status__c = 'Sent',
            Total_Amount__c = 50,
            Due_Date__c = Date.today().addDays(-1),
            Invoice_Date__c = Date.today().addDays(-5)
        );

        Test.startTest();
        SubscriptionHealthService.recalculate(new Set<Id>{ s.Id });
        Test.stopTest();

        Subscription__c updated = [SELECT Health_Score__c, Churn_Risk__c FROM Subscription__c WHERE Id = :s.Id];
        System.assert(updated.Health_Score__c < 100, 'Overdue invoice should reduce health score');
    }

    @IsTest
    static void controllerMethodsAreCallable() {
        Account a = new Account(Name = 'UiCo');
        insert a;

        Plan__c p = new Plan__c(Name = 'PlanU', Price__c = 10, Duration__c = 30, Active__c = true);
        insert p;

        Subscription__c s = new Subscription__c(
            Account__c = a.Id,
            Plan__c = p.Id,
            Start_Date__c = Date.today(),
            Status__c = 'Active',
            Auto_Renew__c = true,
            End_Date__c = Date.today().addDays(30)
        );
        insert s;

        Test.startTest();
        SubscriptionHealthService.recalculate(new Set<Id>{ s.Id });
        Test.stopTest();

        SubscriptionHealthController.HealthSummaryDTO summary = SubscriptionHealthController.getHealthSummary();
        System.assertNotEquals(null, summary);

        SubscriptionHealthController.ExecutiveKpiDTO kpis = SubscriptionHealthController.getExecutiveKpis();
        System.assertNotEquals(null, kpis);
        System.assert(kpis.activeSubscriptions >= 1);

        List<SubscriptionHealthController.ChurnRowDTO> rows = SubscriptionHealthController.getChurnWatchlist();
        System.assertNotEquals(null, rows);
    }

    @IsTest
    static void createRetentionTaskCreatesTask() {
        Account a = new Account(Name = 'TaskCo');
        insert a;

        Plan__c p = new Plan__c(Name = 'PlanT', Price__c = 10, Duration__c = 30, Active__c = true);
        insert p;

        Subscription__c s = new Subscription__c(
            Account__c = a.Id,
            Plan__c = p.Id,
            Start_Date__c = Date.today(),
            Status__c = 'Active',
            Auto_Renew__c = true,
            End_Date__c = Date.today().addDays(30),
            Retention_Offer__c = 'Offer text'
        );
        insert s;

        Test.startTest();
        SubscriptionHealthController.createRetentionTask(s.Id);
        Test.stopTest();

        System.assertEquals(1, [SELECT COUNT() FROM Task WHERE WhatId = :a.Id]);
    }
}
