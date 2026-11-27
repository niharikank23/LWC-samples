import { LightningElement, api} from 'lwc';

export default class ContainerComponent extends LightningElement {
    
   @api hi="Hi";
   @api productList;
   @api parentcalled=false;

   @api handlecall()
   {
    this.parentcalled=true;
   }
 

   
}