import { LightningElement,track } from 'lwc';

export default class ConditionalRendering extends LightningElement {

      @track likeState = false;
    @track answerState = false;
    @track likeStateSize01 = false;
    @track likeStateSize02 = false;
    @track likeStateSize03 = false;
    @track likeStateSize04 = false;
    @track likeStateDisabled = false;
    @track answerStateDisabled = false;
    displaynone3 =false;
    displaynone2=false;
    displaynone1=false; 
    displayText2='Click';
    displayText3='Click';
    displayText1='Click';


    handleOnClick3(event)
    {   
        if(this.displaynone3==false)
        {
            this.displaynone3=true;
            displayText3='Unclick';
        }
        if(this.displaynone3==true)
        {
            this.displaynone3=false;
            displayText3='Click';
        }
    }
    handleOnClick2(event)
    {
        if(this.displaynone2==false)
        {
            this.displaynone2=true;
            displayText2='Unclick';
        }
        if(this.displaynone2==true)
        {
            this.displaynone2=false;
            displayText2='Click';
        }
    }
        handleOnClick1(event)
    {
        if(this.displaynone1==false)
        {
            this.displaynone1=true;
            displayText1='Unclick';
        }
        if(this.displaynone1==true)
        {
            this.displaynone1=false;
            displayText1='Click';
        }
    }

    handleLikeButtonClick() {
        this.likeState = !this.likeState;
    }

    handleAnswerButtonClick() {
        this.answerState = !this.answerState;
    }

    handleLikeButtonSizeClick(event) {
        const buttonNumber = event.target.dataset.buttonNumber;

        this[`likeStateSize${buttonNumber}`] = !this[`likeStateSize${buttonNumber}`];
    }

    handleLikeButtonDisabledClick() {
        this.likeStateDisabled = !this.likeStateDisabled;
    }

    handleAnswerButtonDisabledClick() {
        this.answerStateDisabled = !this.answerStateDisabled;
    }
}