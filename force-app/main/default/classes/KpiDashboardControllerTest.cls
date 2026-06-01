@IsTest
private class KpiDashboardControllerTest {
    @IsTest
    static void getKpiSummary_returnsCounts() {
        Account a = new Account(Name = 'KPI Test Account');
        insert a;

        Plan__c p = new Plan__c(
            Name = 'KPI Plan',
            Price__c = 50,
            Duration__c = 30,
            Features__c = 'X',
            Active__c = true
        );
        insert p;

        Subscription__c sub = new Subscription__c(
            Account__c = a.Id,
            Plan__c = p.Id,
            Start_Date__c = Date.today(),
            Status__c = 'Active',
            Auto_Renew__c = false
        );
        insert sub;

        Invoice__c inv = new Invoice__c(
            Account__c = a.Id,
            Subscription__c = sub.Id,
            Invoice_Date__c = Date.today(),
            Due_Date__c = Date.today().addDays(14),
            Total_Amount__c = 100,
            Status__c = 'Sent'
        );
        insert inv;

        Payment__c pay = new Payment__c(
            Subscription__c = sub.Id,
            Invoice__c = inv.Id,
            Amount__c = 40,
            Payment_Date__c = Date.today(),
            Status__c = 'Paid'
        );
        insert pay;

        Test.startTest();
        KpiDashboardController.KpiSummaryDTO dto = KpiDashboardController.getKpiSummary();
        Test.stopTest();

        System.assertNotEquals(null, dto.activeSubscriptions);
        System.assertNotEquals(null, dto.unpaidInvoices);
        System.assertNotEquals(null, dto.totalPaymentsAmount);
        System.assert(dto.activeSubscriptions >= 1);
        System.assert(dto.unpaidInvoices >= 1);
        System.assertEquals(40, dto.totalPaymentsAmount);
    }
}
