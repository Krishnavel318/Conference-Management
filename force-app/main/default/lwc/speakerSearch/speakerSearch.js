import { LightningElement, track } from 'lwc';
import searchSpeakers from '@salesforce/apex/SpeakerController.searchSpeakers';

export default class SpeakerSearch extends LightningElement {
    name;
    speciality;
    @track speakers = [];

    options = [
        { label: 'Apex', value: 'Apex' },
        { label: 'LWC', value: 'LWC' },
        { label: 'Integrations', value: 'Integrations' },
        { label: 'Architecture', value: 'Architecture' }
    ];

    handleName(e) {
        this.name = e.target.value;
        this.search();
    }

    handleSpeciality(e) {
        this.speciality = e.target.value;
        this.search();
    }

    search() {
        searchSpeakers({ name: this.name, speciality: this.speciality })
            .then(result => {
                this.speakers = result;
            });
    }
}
