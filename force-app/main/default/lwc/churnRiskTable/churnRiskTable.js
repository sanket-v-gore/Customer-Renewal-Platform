import { LightningElement, wire } from 'lwc';
import getChurnWatchlist from '@salesforce/apex/SubscriptionHealthController.getChurnWatchlist';

const COLS = [
    { label: 'Account', fieldName: 'accountName', type: 'text' },
    { label: 'Subscription', fieldName: 'subscriptionName', type: 'text' },
    { label: 'Risk', fieldName: 'churnRisk', type: 'text' },
    { label: 'Score', fieldName: 'healthScore', type: 'number', cellAttributes: { alignment: 'left' } },
    { label: 'Status', fieldName: 'status', type: 'text' },
    {
        label: 'End date',
        fieldName: 'endDate',
        type: 'date',
        typeAttributes: { year: 'numeric', month: '2-digit', day: '2-digit' }
    },
    { label: 'Auto renew', fieldName: 'autoRenewLabel', type: 'text' }
];

export default class ChurnRiskTable extends LightningElement {
    columns = COLS;
    rows;
    error;
    searchKey = '';

    @wire(getChurnWatchlist)
    wiredRows({ data, error }) {
        if (data) {
            this.rows = data.map((r) => ({
                ...r,
                autoRenewLabel: r.autoRenew === true ? 'On' : 'Off'
            }));
            this.error = undefined;
        } else if (error) {
            this.error = error;
            this.rows = undefined;
        }
    }

    handleSearch(event) {
        this.searchKey = (event.target.value || '').toLowerCase();
    }

    get filteredRows() {
        if (!this.rows) {
            return [];
        }
        const key = this.searchKey;
        if (!key) {
            return this.rows;
        }
        return this.rows.filter((r) => {
            const a = (r.accountName || '').toLowerCase();
            const s = (r.subscriptionName || '').toLowerCase();
            return a.includes(key) || s.includes(key);
        });
    }
}
