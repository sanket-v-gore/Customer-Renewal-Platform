public with sharing class SubscriptionDailyJob implements Schedulable {
    public void execute(SchedulableContext sc) {
        runDaily();
    }

    public static void runDaily() {
        sendRenewalReminders();
        processPlanChanges();
        processRenewalsAndExpirations();
    }

    private static void sendRenewalReminders() {
        Date target = Date.today().addDays(3);
        List<Subscription__c> subs = [
            SELECT Id, Account__c, End_Date__c, Status__c, Auto_Renew__c,
                   Plan__r.Name
            FROM Subscription__c
            WHERE End_Date__c = :target
              AND Status__c IN ('Active', 'At_Risk', 'Trial')
        ];
        if (subs.isEmpty()) return;

        Set<Id> accountIds = new Set<Id>();
        for (Subscription__c s : subs) {
            if (s.Account__c != null) accountIds.add(s.Account__c);
        }

        Map<Id, Account> accounts = accountIds.isEmpty()
            ? new Map<Id, Account>()
            : new Map<Id, Account>([
            SELECT Id, Name, Owner.Email
            FROM Account
            WHERE Id IN :accountIds
        ]);

        List<Messaging.SingleEmailMessage> emails = new List<Messaging.SingleEmailMessage>();
        for (Subscription__c s : subs) {
            Account a = accounts.get(s.Account__c);
            if (a == null || a.Owner == null || String.isBlank(a.Owner.Email)) continue;

            String planName = (s.Plan__r == null) ? 'your plan' : s.Plan__r.Name;
            String renewText = s.Auto_Renew__c ? 'This subscription is set to auto-renew.' : 'Auto-renew is OFF.';

            Messaging.SingleEmailMessage msg = new Messaging.SingleEmailMessage();
            msg.setToAddresses(new String[] { a.Owner.Email });
            msg.setSubject('Subscription ending soon: ' + a.Name);
            msg.setPlainTextBody(
                'Reminder: a subscription for ' + a.Name + ' (' + planName + ') ends on ' + String.valueOf(s.End_Date__c) + '.\n\n' +
                renewText + '\n\n' +
                'Subscription Id: ' + s.Id
            );
            emails.add(msg);
        }
        if (!emails.isEmpty()) Messaging.sendEmail(emails, false);
    }

    private static void processPlanChanges() {
        Date today = Date.today();
        List<Subscription__c> toUpdate = [
            SELECT Id, Next_Plan__c, Change_Effective_Date__c, Plan__c, End_Date__c
            FROM Subscription__c
            WHERE Next_Plan__c != null
              AND Change_Effective_Date__c = :today
              AND Status__c IN ('Active', 'At_Risk', 'Trial')
        ];
        for (Subscription__c s : toUpdate) {
            s.Plan__c = s.Next_Plan__c;
            s.Next_Plan__c = null;
            s.Change_Effective_Date__c = null;
            s.End_Date__c = null; // force re-derive from new plan
        }
        if (!toUpdate.isEmpty()) update toUpdate;
    }

    private static void processRenewalsAndExpirations() {
        Date today = Date.today();

        List<Subscription__c> renewSubs = [
            SELECT Id, Account__c, Plan__c, End_Date__c, Status__c, Auto_Renew__c,
                   Discount_Percent__c
            FROM Subscription__c
            WHERE End_Date__c = :today
              AND Auto_Renew__c = true
              AND Status__c IN ('Active', 'At_Risk', 'Trial')
        ];

        Set<Id> planIds = new Set<Id>();
        for (Subscription__c s : renewSubs) if (s.Plan__c != null) planIds.add(s.Plan__c);
        Map<Id, Plan__c> plansById = planIds.isEmpty()
            ? new Map<Id, Plan__c>()
            : new Map<Id, Plan__c>([
                SELECT Id, Price__c, Duration__c
                FROM Plan__c
                WHERE Id IN :planIds
            ]);

        List<Invoice__c> invoices = new List<Invoice__c>();
        List<Payment__c> payments = new List<Payment__c>();
        List<Subscription__c> subUpdates = new List<Subscription__c>();

        for (Subscription__c s : renewSubs) {
            Plan__c p = plansById.get(s.Plan__c);
            if (p == null || p.Duration__c == null || p.Duration__c <= 0) continue;

            Decimal amount = SubscriptionService.computeAmountToCharge(p.Price__c, s.Discount_Percent__c);

            Invoice__c inv = new Invoice__c(
                Account__c = s.Account__c,
                Subscription__c = s.Id,
                Invoice_Date__c = today,
                Due_Date__c = today,
                Total_Amount__c = amount,
                Status__c = 'Paid'
            );
            invoices.add(inv);

            Date newEnd = s.End_Date__c.addDays(Integer.valueOf(p.Duration__c));
            String newStatus = (s.Status__c == 'Trial') ? 'Active' : 'Active';

            subUpdates.add(new Subscription__c(
                Id = s.Id,
                End_Date__c = newEnd,
                Status__c = newStatus
            ));
        }

        if (!invoices.isEmpty()) insert invoices;

        // Create payments after invoices so we can link them
        Map<Id, Invoice__c> invBySub = new Map<Id, Invoice__c>();
        for (Invoice__c inv : invoices) {
            invBySub.put(inv.Subscription__c, inv);
        }

        for (Subscription__c s : renewSubs) {
            Plan__c p = plansById.get(s.Plan__c);
            if (p == null || p.Duration__c == null || p.Duration__c <= 0) continue;

            Decimal amount = SubscriptionService.computeAmountToCharge(p.Price__c, s.Discount_Percent__c);
            Invoice__c inv = invBySub.get(s.Id);
            payments.add(new Payment__c(
                Subscription__c = s.Id,
                Amount__c = amount,
                Payment_Date__c = today,
                Status__c = 'Paid',
                Invoice__c = inv == null ? null : inv.Id
            ));
        }

        if (!payments.isEmpty()) insert payments;
        if (!subUpdates.isEmpty()) update subUpdates;

        // Expire anything past end date with no auto-renew
        List<Subscription__c> expireSubs = [
            SELECT Id
            FROM Subscription__c
            WHERE End_Date__c < :today
              AND Auto_Renew__c = false
              AND Status__c IN ('Active', 'At_Risk', 'Trial')
        ];
        for (Subscription__c s : expireSubs) {
            s.Status__c = 'Expired';
        }
        if (!expireSubs.isEmpty()) update expireSubs;
    }
}

