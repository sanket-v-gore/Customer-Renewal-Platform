public with sharing class SubscriptionHealthEvaluator implements Queueable {
    private final Set<Id> subscriptionIds;

    public SubscriptionHealthEvaluator(Set<Id> subscriptionIds) {
        this.subscriptionIds = subscriptionIds == null ? new Set<Id>() : new Set<Id>(subscriptionIds);
    }

    public void execute(QueueableContext context) {
        SubscriptionHealthService.recalculate(subscriptionIds);
    }
}
