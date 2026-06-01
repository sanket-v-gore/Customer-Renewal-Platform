public with sharing class KpiDashboardController {
    public class KpiSummaryDTO {
        @AuraEnabled
        public Integer activeSubscriptions;
        @AuraEnabled
        public Integer unpaidInvoices;
        @AuraEnabled
        public Decimal totalPaymentsAmount;
    }

    /**
     * Org-wide KPI snapshot for the Subscription Management dashboard.
     * - Active Subscriptions: Status = Active
     * - Unpaid Invoices: Status = Draft or Sent (not Paid / not Void)
     * - Total Payments: sum of Amount for payments with Status = Paid
     */
    @AuraEnabled(cacheable=true)
    public static KpiSummaryDTO getKpiSummary() {
        KpiSummaryDTO dto = new KpiSummaryDTO();

        dto.activeSubscriptions = (Integer) [
            SELECT COUNT()
            FROM Subscription__c
            WHERE Status__c = 'Active'
        ];

        dto.unpaidInvoices = (Integer) [
            SELECT COUNT()
            FROM Invoice__c
            WHERE Status__c IN ('Draft', 'Sent')
        ];

        AggregateResult[] payAgg = [
            SELECT SUM(Amount__c) totalAmt
            FROM Payment__c
            WHERE Status__c = 'Paid'
        ];
        Decimal sumPay = (Decimal) payAgg[0].get('totalAmt');
        dto.totalPaymentsAmount = sumPay != null ? sumPay.setScale(2) : 0;

        return dto;
    }
}
