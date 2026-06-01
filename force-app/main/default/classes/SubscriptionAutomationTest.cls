@IsTest
private class SubscriptionAutomationTest {
    @IsTest
    static void testEndDateDerivedOnCreate() {
        Account a = new Account(Name = 'Acme');
        insert a;

        Plan__c p = new Plan__c(Name = 'Basic', Price__c = 10, Duration__c = 30, Features__c = 'A,B', Active__c = true);
        insert p;

        Date startDt = Date.today();
        Subscription__c s = new Subscription__c(
            Account__c = a.Id,
            Plan__c = p.Id,
            Start_Date__c = startDt,
            Status__c = 'Active',
            Auto_Renew__c = false
        );
        insert s;

        Subscription__c inserted = [SELECT End_Date__c FROM Subscription__c WHERE Id = :s.Id];
        System.assertEquals(startDt.addDays(30), inserted.End_Date__c, 'End date should be derived from plan duration');
    }

    @IsTest
    static void testAutoRenewCreatesPaymentAndExtendsSubscription() {
        Account a = new Account(Name = 'Globex');
        insert a;

        Plan__c p = new Plan__c(Name = 'Pro', Price__c = 100, Duration__c = 30, Features__c = 'Pro', Active__c = true);
        insert p;

        Date startDt = Date.today().addDays(-30);
        Subscription__c s = new Subscription__c(
            Account__c = a.Id,
            Plan__c = p.Id,
            Start_Date__c = startDt,
            End_Date__c = Date.today(),
            Status__c = 'Active',
            Auto_Renew__c = true,
            Discount_Percent__c = 10
        );
        insert s;

        Test.startTest();
        SubscriptionDailyJob.runDaily();
        Test.stopTest();

        Subscription__c updated = [
            SELECT End_Date__c, Status__c
            FROM Subscription__c
            WHERE Id = :s.Id
        ];
        System.assertEquals(Date.today().addDays(30), updated.End_Date__c, 'Subscription should be extended by plan duration');
        System.assertEquals('Active', updated.Status__c);

        List<Invoice__c> invs = [SELECT Id, Total_Amount__c, Status__c FROM Invoice__c WHERE Subscription__c = :s.Id];
        System.assertEquals(1, invs.size(), 'Invoice should be created on renewal');
        System.assertEquals(90, invs[0].Total_Amount__c, 'Discount should be applied to invoice amount');

        List<Payment__c> pays = [SELECT Id, Amount__c, Status__c, Invoice__c FROM Payment__c WHERE Subscription__c = :s.Id];
        System.assertEquals(1, pays.size(), 'Payment should be created on renewal');
        System.assertEquals(invs[0].Id, pays[0].Invoice__c, 'Payment should link to invoice');
        System.assertEquals(90, pays[0].Amount__c, 'Discount should be applied to payment amount');
    }

    @IsTest
    static void testExpireWhenNotRenewed() {
        Account a = new Account(Name = 'Initech');
        insert a;

        Plan__c p = new Plan__c(Name = 'Std', Price__c = 25, Duration__c = 30, Features__c = 'Std', Active__c = true);
        insert p;

        Subscription__c s = new Subscription__c(
            Account__c = a.Id,
            Plan__c = p.Id,
            Start_Date__c = Date.today().addDays(-31),
            End_Date__c = Date.today().addDays(-1),
            Status__c = 'Active',
            Auto_Renew__c = false
        );
        insert s;

        Test.startTest();
        SubscriptionDailyJob.runDaily();
        Test.stopTest();

        Subscription__c updated = [SELECT Status__c FROM Subscription__c WHERE Id = :s.Id];
        System.assertEquals('Expired', updated.Status__c, 'Should expire when past end date and auto-renew is off');
    }
}

