
import {getRecord,getFieldValue} from 'lightning/uiRecordApi';
import { LightningElement,api,wire } from 'lwc';
import CASE_NUMBER from "@salesforce/schema/Case.CaseNumber";
import CASE_ORIGIN from "@salesforce/schema/Case.Origin";


export default class LoadRecord extends LightningElement {

    @api recordId;
    fields=[CASE_NUMBER,CASE_ORIGIN];
    

    @wire( getRecord, {recordId:'$recordId',fields:'$fields'})casevar;
    

    get caseNumber()
    {
        
        return getFieldValue(this.casevar.data,CASE_NUMBER);
    }
    get caseOrigin()
    {
        return getFieldValue(this.casevar.data,CASE_ORIGIN);
    }
}

