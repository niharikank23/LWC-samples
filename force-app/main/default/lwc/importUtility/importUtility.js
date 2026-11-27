import { LightningElement } from 'lwc';
import logo from "@salesforce/resourceUrl/buttlerflyimage";
import ShowInProd from "@salesforce/label/c.showinprod";

export default class ImportUtility extends LightningElement {

    src=logo;
    
    get prodValue(){
        return this.ShowInProd=="true"?true:false;
    }

}