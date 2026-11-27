import { LightningElement, api } from 'lwc';

export default class GrandChildComponent extends LightningElement {
    @api grandProductPrice;
    selectedValue='Child to parent communication';

    
   handleonclick(){
    const event = new CustomEvent('select1',{
    detail:this.selectedValue
   });

    this.dispatchEvent(event);
   }
}