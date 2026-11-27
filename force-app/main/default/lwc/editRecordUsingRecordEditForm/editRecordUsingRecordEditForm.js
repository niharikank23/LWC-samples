import { LightningElement, api } from 'lwc';

const FIELDS=['CaseNumber','Origin', 'Status'];
export default class EditRecordUsingRecordEditForm extends LightningElement {

    @api recordId;
    fields=FIELDS;
    

}