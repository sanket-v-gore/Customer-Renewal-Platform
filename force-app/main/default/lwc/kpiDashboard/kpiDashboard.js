import { LightningElement, wire } from 'lwc';
import getKpiSummary from '@salesforce/apex/KpiDashboardController.getKpiSummary';

export default class KpiDashboard extends LightningElement {
    data;
    error;

    @wire(getKpiSummary)
    wiredSummary({ data, err }) {
        if (data) {
            this.data = data;
            this.error = undefined;
        } else if (err) {
            this.error = err;
            this.data = undefined;
        }
    }

    get paymentsDisplay() {
        if (!this.data || this.data.totalPaymentsAmount == null) {
            return '—';
        }
        try {
            return new Intl.NumberFormat(undefined, { style: 'currency', currency: 'INR' }).format(
                this.data.totalPaymentsAmount
            );
        } catch (e) {
            return `${this.data.totalPaymentsAmount}`;
        }
    }

    get message() {
        if (this.error && this.error.body && this.error.body.message) {
            return this.error.body.message;
        }
        if (this.error) {
            return 'Unable to load KPIs.';
        }
        return '';
    }
}
