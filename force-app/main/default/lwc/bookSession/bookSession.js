import { LightningElement, wire, track } from 'lwc';
import { subscribe, MessageContext } from 'lightning/messageService';
import SPEAKER_CHANNEL from '@salesforce/messageChannel/speakerSelected__c';
import isSpeakerAvailable from '@salesforce/apex/SpeakerController.isSpeakerAvailable';
import getSessionsByDate from '@salesforce/apex/SpeakerController.getSessionsByDate';
import createAssignment from '@salesforce/apex/SpeakerController.createAssignment';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

export default class BookSession extends LightningElement {
    @track speaker;
    selectedDate;
    @track sessions = [];
    selectedSession = null;
    disableCreate = true;
    today = new Date().toISOString().split('T')[0];

    @wire(MessageContext) messageContext;

    connectedCallback() {
        subscribe(this.messageContext, SPEAKER_CHANNEL, (msg) => {
            this.speaker = msg.speaker;
        });
    }

    


    handleDate(e) {
        this.selectedDate = e.target.value;

        isSpeakerAvailable({
            speakerId: this.speaker.Id,
            sessionDate: this.selectedDate
        }).then(isAvailable => {
            if (!isAvailable) {
                this.disableCreate = true;
                this.dispatchEvent(new ShowToastEvent({
                    title: 'Error',
                    message: 'Slot is already booked, try another date',
                    variant: 'error'
                }));
            } else {
                getSessionsByDate({ sessionDate: this.selectedDate })
                    .then(res => {
                        this.sessions = [...res];
                        this.disableCreate = false;
                    });
            }
        });
    }

    get hasSessions() {
    return this.sessions.length > 0;
}

get sessionOptions() {
    return this.sessions.map(s => ({
        label: s.Name,
        value: s.Id
    }));
}


    handleSession(e) {
        this.selectedSession = e.detail.value;
    }

    

    create() {
        createAssignment({
            speakerId: this.speaker.Id,
            sessionId: this.selectedSession
        }).then(() => {
        this.dispatchEvent(
            new ShowToastEvent({
                title: 'Success',
                message: 'Speaker assignment created successfully',
                variant: 'success'
            })
        );

        // Optional UX reset
        this.selectedSession = null;
        this.sessions = [];
        this.disableCreate = true;
    })
    .catch(error => {
        this.dispatchEvent(
            new ShowToastEvent({
                title: 'Error',
                message: error.body?.message || 'Error creating assignment',
                variant: 'error'
            })
        );
    });
    }
}
