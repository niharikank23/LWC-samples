import { LightningElement } from 'lwc';
import { createRecord } from 'lightning/uiRecordApi';
import CASE_OBJECT from "@salesforce/schema/Case";
import NAME_FIELD from "@salesforce/schema/Case.Subject"
import STATUS from "@salesforce/schema/Case.Status"
import TYPE_FIELD from "@salesforce/schema/Case.Type"
import PRIORITY_FIELD from "@salesforce/schema/Case.Priority"

export default class CustomCaseCreator extends LightningElement {

    subject='';
    status='';
    priority='';
    type='';


    handlesubject(event){
        this.subject=event.target.value;
    }

    handlestatus(event){
        this.status=event.target.value;
    }

    handlepriority(event){
        this.priority=event.target.value;
    }

    handletype(event){
        this.type=event.target.value;
    }
    async createCaseHandler(){
        const fields = {};
        fields[NAME_FIELD.fieldApiName] = this.subject;
        fields[STATUS.fieldApiName] = this.status;
        fields[TYPE_FIELD.fieldApiName] = this.type;
        fields[PRIORITY_FIELD.fieldApiName] = this.priority;
        /**const fields = {};
    // Map the user input to the fields
    fields[NAME_FIELD.fieldApiName] = this.name;

    // Configure your recordInput object with the object and field API names
    const recordInput = { apiName: ACCOUNT_OBJECT.objectApiName, fields };
 */
        const recordInput = { apiName: CASE_OBJECT.objectApiName, fields };
       await  createRecord(recordInput)
       .then(record=>
        {
            console.log(record);
            alert('Case created'+ record.id);

        })
       .catch(error=>
        {
            console.log('some error occured');

        })
    }
}