import { LightningElement,api } from 'lwc';

export default class OwnerComponent extends LightningElement {

     a='hello container';
     productListOwner=[
        {
            id:'1',
            name:'Shoe',
            price:'12'
        },
        {   
            id:'2',
            name:'Sock',
            price:'2'

        },
        {
            id:'3',
            name:'Rack',
            price:'25'

        }
     ];
     callChildMethod(event)
     {
        this.template.querySelector('c-container-component').handlecall();
        
     }
}