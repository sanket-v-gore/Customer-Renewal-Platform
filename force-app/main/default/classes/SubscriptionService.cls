public with sharing class SubscriptionService {
    public class SubscriptionAmounts {
        @AuraEnabled public Decimal planPrice;
        @AuraEnabled public Decimal discountPercent;
        @AuraEnabled public Decimal amountToCharge;
    }

    public static Date computeEndDate(Date startDate, Integer durationDays) {
        if (startDate == null || durationDays == null || durationDays <= 0) return null;
        return startDate.addDays(durationDays);
    }

    public static Decimal computeAmountToCharge(Decimal planPrice, Decimal discountPercent) {
        Decimal price = (planPrice == null) ? 0 : planPrice;
        Decimal discount = (discountPercent == null) ? 0 : discountPercent;
        if (discount < 0) discount = 0;
        if (discount > 100) discount = 100;
        Decimal factor = (100 - discount) / 100;
        return (price * factor).setScale(2);
    }

    public static void applyDerivedFields(List<Subscription__c> subs, Map<Id, Plan__c> plansById) {
        for (Subscription__c s : subs) {
            if (s.Plan__c == null) continue;
            Plan__c p = plansById.get(s.Plan__c);
            if (p == null) continue;

            if (s.Start_Date__c != null) {
                if (p.Is_Trial_Plan__c) {
                    s.Is_Trial__c = true;
                    if (p.Trial_Duration__c != null && p.Trial_Duration__c > 0) {
                        s.Trial_End_Date__c = s.Start_Date__c.addDays(Integer.valueOf(p.Trial_Duration__c));
                    }
                } else {
                    s.Is_Trial__c = false;
                    s.Trial_End_Date__c = null;
                }
            }

            if (s.End_Date__c == null && s.Start_Date__c != null && p.Duration__c != null) {
                s.End_Date__c = computeEndDate(s.Start_Date__c, Integer.valueOf(p.Duration__c));
            }
        }
    }
}

