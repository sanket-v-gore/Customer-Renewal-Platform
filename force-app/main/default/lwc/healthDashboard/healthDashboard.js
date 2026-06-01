import { LightningElement, wire } from 'lwc';
import getHealthSummary from '@salesforce/apex/SubscriptionHealthController.getHealthSummary';
import getExecutiveKpis from '@salesforce/apex/SubscriptionHealthController.getExecutiveKpis';

export default class HealthDashboard extends LightningElement {
    summary;
    summaryError;
    kpis;
    kpisError;

    @wire(getHealthSummary)
    wiredSummary({ data, error }) {
        if (data) {
            this.summary = data;
            this.summaryError = undefined;
        } else if (error) {
            this.summaryError = error;
            this.summary = undefined;
        }
    }

    @wire(getExecutiveKpis)
    wiredKpis({ data, error }) {
        if (data) {
            this.kpis = data;
            this.kpisError = undefined;
        } else if (error) {
            this.kpisError = error;
            this.kpis = undefined;
        }
    }

    get avgScoreDisplay() {
        if (!this.summary || this.summary.avgScore == null) {
            return '—';
        }
        return Number(this.summary.avgScore).toFixed(1);
    }

    get mrrDisplay() {
        if (!this.kpis) return '—';
        return this.formatMoney(this.kpis.estimatedMRR);
    }

    get lossDisplay() {
        if (!this.kpis) return '—';
        return this.formatMoney(this.kpis.predictedMonthlyLoss);
    }

    get renewalDisplay() {
        if (!this.kpis) return '—';
        return `${Number(this.kpis.renewalRatePct).toFixed(1)}%`;
    }

    get churnDisplay() {
        if (!this.kpis) return '—';
        return `${Number(this.kpis.churnRatePct).toFixed(1)}%`;
    }

    formatMoney(value) {
        if (value == null) return '—';
        try {
            return new Intl.NumberFormat(undefined, { style: 'currency', currency: 'INR' }).format(value);
        } catch (e) {
            return `${value}`;
        }
    }
}
