import { LightningElement, track, wire } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { getRecord, getFieldValue } from 'lightning/uiRecordApi';
import STUDENT_ID from '@salesforce/user/Id';
import NAME_FIELD from '@salesforce/schema/User.Name';
import createChangeRequest from '@salesforce/apex/ChangeRequestController.createChangeRequest';

const STUDENT_FIELDS = [NAME_FIELD];

export default class StudentChangeRequest extends LightningElement {
    @track requestType = '';
    @track newValue = '';
    @track oldValue = '';
    @track reason = '';
    @track isLoading = false;
    
    requestTypeOptions = [
        { label: 'Alteração de Email', value: 'Email Change' },
        { label: 'Alteração de Telefone', value: 'Phone Change' },
        { label: 'Alteração de Endereço', value: 'Address Change' },
        { label: 'Outros', value: 'Other' }
    ];

    @wire(getRecord, { recordId: STUDENT_ID, fields: STUDENT_FIELDS })
    student;

    get studentName() {
        return getFieldValue(this.student.data, NAME_FIELD);
    }

    handleRequestTypeChange(event) {
        this.requestType = event.detail.value;
        // Aqui poderia buscar o valor atual do campo específico
        this.oldValue = 'Valor atual será preenchido automaticamente';
    }

    handleNewValueChange(event) {
        this.newValue = event.detail.value;
    }

    handleReasonChange(event) {
        this.reason = event.detail.value;
    }

    async handleSubmit() {
        if (!this.validateForm()) {
            return;
        }

        this.isLoading = true;
        
        try {
            const changeRequest = {
                Student__c: STUDENT_ID,
                Request_Type__c: this.requestType,
                New_Value__c: this.newValue,
                Old_Value__c: this.oldValue,
                Reason__c: this.reason
            };

            await createChangeRequest({ changeRequest: changeRequest });
            
            this.showToast('Sucesso', 'Solicitação enviada com sucesso!', 'success');
            this.resetForm();
            
        } catch (error) {
            this.showToast('Erro', error.body.message, 'error');
        } finally {
            this.isLoading = false;
        }
    }

    validateForm() {
        const inputs = this.template.querySelectorAll('lightning-input, lightning-textarea');
        let isValid = true;

        inputs.forEach(input => {
            if (input.required && !input.value) {
                input.setCustomValidity('Este campo é obrigatório');
                isValid = false;
            } else {
                input.setCustomValidity('');
            }
            input.reportValidity();
        });

        return isValid;
    }

    resetForm() {
        this.requestType = '';
        this.newValue = '';
        this.oldValue = '';
        this.reason = '';
    }

    handleCancel() {
        this.resetForm();
    }

    showToast(title, message, variant) {
        this.dispatchEvent(new ShowToastEvent({
            title: title,
            message: message,
            variant: variant
        }));
    }
}