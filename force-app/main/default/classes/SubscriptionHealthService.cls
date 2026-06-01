public with sharing class SubscriptionHealthService {
    public static void recalculate(Set<Id> subscriptionIds) {
        if (subscriptionIds == null || subscriptionIds.isEmpty()) {
            return;
        }

        List<Subscription__c> subs = [
            SELECT Id, Status__c, End_Date__c, Auto_Renew__c
            FROM Subscription__c
            WHERE Id IN :subscriptionIds
        ];

        Map<Id, Integer> overdueInvoicesBySub = new Map<Id, Integer>();
        for (AggregateResult ar : [
            SELECT Subscription__c sid, COUNT(Id) cnt
            FROM Invoice__c
            WHERE
                Subscription__c IN :subscriptionIds
                AND Status__c IN ('Draft', 'Sent')
                AND Due_Date__c < TODAY
            GROUP BY Subscription__c
        ]) {
            overdueInvoicesBySub.put((Id) ar.get('sid'), (Integer) ar.get('cnt'));
        }

        Map<Id, Integer> failedPaymentsBySub = new Map<Id, Integer>();
        for (AggregateResult ar : [
            SELECT Subscription__c sid, COUNT(Id) cnt
            FROM Payment__c
            WHERE Subscription__c IN :subscriptionIds AND Status__c = 'Failed'
            GROUP BY Subscription__c
        ]) {
            failedPaymentsBySub.put((Id) ar.get('sid'), (Integer) ar.get('cnt'));
        }

        Date today = Date.today();
        List<Subscription__c> toUpdate = new List<Subscription__c>();

        for (Subscription__c s : subs) {
            Integer score = 100;
            List<String> reasons = new List<String>();

            Integer overdue = overdueInvoicesBySub.containsKey(s.Id) ? overdueInvoicesBySub.get(s.Id) : 0;
            Integer failed = failedPaymentsBySub.containsKey(s.Id) ? failedPaymentsBySub.get(s.Id) : 0;

            if (s.Status__c == 'At_Risk') {
                score -= 25;
                reasons.add('Status is At Risk');
            } else if (s.Status__c == 'Expired' || s.Status__c == 'Cancelled') {
                score -= 50;
                reasons.add('Terminal status: ' + s.Status__c);
            }

            if (s.End_Date__c != null) {
                Integer daysToEnd = today.daysBetween(s.End_Date__c);
                if (daysToEnd >= 0 && daysToEnd <= 7) {
                    score -= 30;
                    reasons.add('Ends within 7 days');
                } else if (daysToEnd >= 0 && daysToEnd <= 14) {
                    score -= 15;
                    reasons.add('Ends within 14 days');
                } else if (daysToEnd < 0) {
                    score -= 10;
                    reasons.add('End date is in the past');
                }
            }

            if (s.Auto_Renew__c == false) {
                score -= 10;
                reasons.add('Auto renew is off');
            }

            if (overdue > 0) {
                score -= Math.min(40, overdue * 20);
                reasons.add('Overdue unpaid invoice(s): ' + overdue);
            }

            if (failed > 0) {
                score -= 25;
                reasons.add('Failed payment attempt(s): ' + failed);
            }

            if (score < 0) {
                score = 0;
            }
            if (score > 100) {
                score = 100;
            }

            String risk = 'Low';
            if (score < 45 || (failed > 0 && score < 70)) {
                risk = 'High';
            } else if (score < 70) {
                risk = 'Medium';
            }

            if (s.End_Date__c != null) {
                Integer daysToEnd = today.daysBetween(s.End_Date__c);
                if (daysToEnd >= 0 && daysToEnd <= 7 && s.Auto_Renew__c == false) {
                    risk = 'High';
                    reasons.add('Non-renewing and ending soon');
                }
            }

            if (s.Status__c == 'Expired' || s.Status__c == 'Cancelled') {
                risk = 'High';
            }

            toUpdate.add(
                new Subscription__c(
                    Id = s.Id,
                    Health_Score__c = score,
                    Churn_Risk__c = risk,
                    Retention_Offer__c = retentionOfferFor(risk),
                    Last_Risk_Reason__c = String.join(reasons, '; ')
                )
            );
        }

        if (!toUpdate.isEmpty()) {
            update toUpdate;
        }
    }

    private static String retentionOfferFor(String risk) {
        if (risk == 'High') {
            return 'Recommended: 15% discount for 2 billing cycles + quick win onboarding review.';
        }
        if (risk == 'Medium') {
            return 'Recommended: 10% discount on next renewal OR a 7-day extension.';
        }
        return 'Keep engaged: share usage/value summary and proactive check-in.';
    }
}
