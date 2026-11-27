import { LightningElement,api } from 'lwc';

export default class ChildComponent extends LightningElement {

    name = 'Niharika';
    @api dob = '23-Aug';
    @api productId;
    @api productName;
    @api productPrice;
    display;

   handleclick(event)
   {
        this.display=event.detail;
   }
}
