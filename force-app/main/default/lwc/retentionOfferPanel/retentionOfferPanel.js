import { LightningElement, wire } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { refreshApex } from '@salesforce/apex';

import getTopRetentionTargets from '@salesforce/apex/SubscriptionHealthController.getTopRetentionTargets';
import createRetentionTask from '@salesforce/apex/SubscriptionHealthController.createRetentionTask';

export default class RetentionOfferPanel extends LightningElement {
    targets;
    error;
    wiredTargetsResult;

    @wire(getTopRetentionTargets)
    wiredTargets(value) {
        this.wiredTargetsResult = value;
        const { data, error } = value;
        if (data) {
            this.targets = data;
            this.error = undefined;
        } else if (error) {
            this.error = error;
            this.targets = undefined;
        }
    }

    get errorMessage() {
        return this.error?.body?.message || '';
    }

    async handleCreateTask(event) {
        const subscriptionId = event.currentTarget.dataset.id;
        try {
            await createRetentionTask({ subscriptionId });
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Follow-up task created',
                    variant: 'success'
                })
            );
            await refreshApex(this.wiredTargetsResult);
        } catch (e) {
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Could not create task',
                    message: e?.body?.message || e?.message || 'Unknown error',
                    variant: 'error'
                })
            );
        }
    }
}
