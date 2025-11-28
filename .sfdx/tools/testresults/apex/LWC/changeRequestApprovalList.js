import { LightningElement, wire } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import getPendingChangeRequests from '@salesforce/apex/ChangeRequestApprovalService.getPendingChangeRequests';

export default class ChangeRequestApprovalList extends NavigationMixin(LightningElement) {
    columns = [
        { label: 'Número', fieldName: 'Name', type: 'text' },
        { label: 'Aluno', fieldName: 'Student__r.Name', type: 'text' },
        { label: 'Tipo', fieldName: 'Request_Type__c', type: 'text' },
        { label: 'Data Criação', fieldName: 'Created_Date__c', type: 'date' },
        {
            type: 'action',
            typeAttributes: { rowActions: this.getRowActions }
        }
    ];

    @wire(getPendingChangeRequests)
    changeRequests;

    getRowActions(row, doneCallback) {
        const actions = [
            { label: 'Revisar', name: 'review' }
        ];
        doneCallback(actions);
    }

    handleRowAction(event) {
        const action = event.detail.action;
        const row = event.detail.row;
        
        if (action.name === 'review') {
            this.navigateToDetail(row.Id);
        }
    }

    navigateToDetail(recordId) {
        this[NavigationMixin.Navigate]({
            type: 'standard__recordPage',
            attributes: {
                recordId: recordId,
                objectApiName: 'Change_Request__c',
                actionName: 'view'
            }
        });
    }
}