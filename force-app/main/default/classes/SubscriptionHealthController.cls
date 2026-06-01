public with sharing class SubscriptionHealthController {
    public class HealthSummaryDTO {
        @AuraEnabled public Integer healthyLow;
        @AuraEnabled public Integer watchMedium;
        @AuraEnabled public Integer criticalHigh;
        @AuraEnabled public Decimal avgScore;
    }

    public class ExecutiveKpiDTO {
        @AuraEnabled public Integer activeSubscriptions;
        @AuraEnabled public Decimal estimatedMRR;
        @AuraEnabled public Decimal renewalRatePct;
        @AuraEnabled public Decimal churnRatePct;
        @AuraEnabled public Integer atRiskHighCount;
        @AuraEnabled public Decimal predictedMonthlyLoss;
    }

    public class ChurnRowDTO {
        @AuraEnabled public Id subscriptionId;
        @AuraEnabled public String subscriptionName;
        @AuraEnabled public Id accountId;
        @AuraEnabled public String accountName;
        @AuraEnabled public Date endDate;
        @AuraEnabled public Boolean autoRenew;
        @AuraEnabled public Decimal healthScore;
        @AuraEnabled public String churnRisk;
        @AuraEnabled public String retentionOffer;
        @AuraEnabled public String lastReason;
        @AuraEnabled public String status;
    }

    @AuraEnabled(cacheable=true)
    public static HealthSummaryDTO getHealthSummary() {
        HealthSummaryDTO dto = new HealthSummaryDTO();
        dto.healthyLow = 0;
        dto.watchMedium = 0;
        dto.criticalHigh = 0;
        dto.avgScore = null;

        AggregateResult[] riskCounts = [
            SELECT Churn_Risk__c tier, COUNT(Id) cnt
            FROM Subscription__c
            GROUP BY Churn_Risk__c
        ];
        for (AggregateResult ar : riskCounts) {
            String tier = (String) ar.get('tier');
            if (tier == null) {
                continue;
            }
            Integer c = (Integer) ar.get('cnt');
            if (tier == 'Low') {
                dto.healthyLow = c;
            } else if (tier == 'Medium') {
                dto.watchMedium = c;
            } else if (tier == 'High') {
                dto.criticalHigh = c;
            }
        }

        AggregateResult avg = [
            SELECT AVG(Health_Score__c) avgScore
            FROM Subscription__c
            WHERE Health_Score__c != NULL
        ][0];
        dto.avgScore = (Decimal) avg.get('avgScore');
        return dto;
    }

    @AuraEnabled(cacheable=true)
    public static ExecutiveKpiDTO getExecutiveKpis() {
        ExecutiveKpiDTO k = new ExecutiveKpiDTO();

        Integer total = (Integer) [SELECT COUNT() FROM Subscription__c];
        Integer churned = (Integer) [
            SELECT COUNT()
            FROM Subscription__c
            WHERE Status__c IN ('Expired', 'Cancelled')
        ];
        k.churnRatePct = total == 0 ? 0 : (Decimal.valueOf(churned) / Decimal.valueOf(total)) * 100;

        List<Subscription__c> activeSubs = [
            SELECT Id, Auto_Renew__c, Plan__r.Price__c
            FROM Subscription__c
            WHERE Status__c = 'Active'
        ];
        k.activeSubscriptions = activeSubs.size();
        Decimal mrr = 0;
        Integer renewOn = 0;
        for (Subscription__c s : activeSubs) {
            if (s.Plan__r.Price__c != null) {
                mrr += s.Plan__r.Price__c;
            }
            if (s.Auto_Renew__c == true) {
                renewOn++;
            }
        }
        k.estimatedMRR = mrr.setScale(2);
        k.renewalRatePct = activeSubs.isEmpty()
            ? 0
            : (Decimal.valueOf(renewOn) / Decimal.valueOf(activeSubs.size())) * 100;

        k.atRiskHighCount = (Integer) [
            SELECT COUNT()
            FROM Subscription__c
            WHERE Churn_Risk__c = 'High'
        ];

        Decimal loss = 0;
        for (Subscription__c s : [
            SELECT Plan__r.Price__c
            FROM Subscription__c
            WHERE Churn_Risk__c = 'High' AND Status__c IN ('Active', 'Trial', 'At_Risk')
        ]) {
            if (s.Plan__r.Price__c != null) {
                loss += s.Plan__r.Price__c;
            }
        }
        k.predictedMonthlyLoss = loss.setScale(2);
        return k;
    }

    @AuraEnabled(cacheable=true)
    public static List<ChurnRowDTO> getChurnWatchlist() {
        List<ChurnRowDTO> rows = new List<ChurnRowDTO>();
        for (Subscription__c s : [
            SELECT
                Id,
                Name,
                Account__c,
                Account__r.Name,
                End_Date__c,
                Auto_Renew__c,
                Health_Score__c,
                Churn_Risk__c,
                Retention_Offer__c,
                Last_Risk_Reason__c,
                Status__c
            FROM Subscription__c
            WHERE
                Churn_Risk__c IN ('Medium', 'High')
                OR Health_Score__c < 60
            ORDER BY Health_Score__c ASC NULLS LAST, End_Date__c ASC NULLS LAST
            LIMIT 200
        ]) {
            ChurnRowDTO r = new ChurnRowDTO();
            r.subscriptionId = s.Id;
            r.subscriptionName = s.Name;
            r.accountId = s.Account__c;
            r.accountName = s.Account__r.Name;
            r.endDate = s.End_Date__c;
            r.autoRenew = s.Auto_Renew__c;
            r.healthScore = s.Health_Score__c;
            r.churnRisk = s.Churn_Risk__c;
            r.retentionOffer = s.Retention_Offer__c;
            r.lastReason = s.Last_Risk_Reason__c;
            r.status = s.Status__c;
            rows.add(r);
        }
        return rows;
    }

    @AuraEnabled(cacheable=true)
    public static List<ChurnRowDTO> getTopRetentionTargets() {
        List<ChurnRowDTO> all = getChurnWatchlist();
        List<ChurnRowDTO> top = new List<ChurnRowDTO>();
        Integer i = 0;
        for (ChurnRowDTO r : all) {
            top.add(r);
            i++;
            if (i >= 5) {
                break;
            }
        }
        return top;
    }

    @AuraEnabled
    public static void createRetentionTask(Id subscriptionId) {
        if (subscriptionId == null) {
            throw new AuraHandledException('Subscription Id is required.');
        }
        Subscription__c s = [
            SELECT Id, Account__c, Retention_Offer__c, Name
            FROM Subscription__c
            WHERE Id = :subscriptionId
            LIMIT 1
        ];
        if (s.Account__c == null) {
            throw new AuraHandledException('This subscription has no Account to relate the task to.');
        }
        insert new Task(
            Subject = 'Retention follow-up: ' + s.Name,
            Description = s.Retention_Offer__c,
            WhatId = s.Account__c,
            Status = 'Not Started',
            Priority = 'High'
        );
    }
}
