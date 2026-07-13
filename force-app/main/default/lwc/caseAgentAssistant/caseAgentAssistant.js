import { LightningElement, api, track, wire } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import getCaseDetails from '@salesforce/apex/CaseAgentController.getCaseDetails';
import getRelatedCases from '@salesforce/apex/CaseAgentController.getRelatedCases';
import getWeather from '@salesforce/apex/CaseAgentController.getWeather';
import createFollowUpTask from '@salesforce/apex/CaseAgentController.createFollowUpTask';
export default class CaseAgentAssistant extends LightningElement {
// @api makes this property settable from the parent (the record page)
// recordId is automatically set by Salesforce to the current record's Id
@api recordId;
// @track makes these properties reactive
// When they change, the HTML template automatically re-renders
@track caseDetails;
@track relatedCases = [];
@track weatherData;
@track weatherError;
@track isLoading = true;
@track taskSubject = 'Follow up with customer';
@track taskMessage;
@track isCreatingTask = false;
// -------------------------------------------------------
// WIRE: Automatically fetch case details when component loads
// -------------------------------------------------------
@wire(getCaseDetails, { caseId: '$recordId' })
wiredCaseDetails({ error, data }) {
if (data) {
this.caseDetails = data;
// Once we have the case details, fetch related cases and weather
this.loadRelatedCases();
if (data.customerCity) {
this.loadWeather(data.customerCity);
}
this.isLoading = false;
} else if (error) {
console.error('Error fetching case details:', error);
this.isLoading = false;
}
}
// -------------------------------------------------------
// Load related cases using imperative Apex call
// -------------------------------------------------------
loadRelatedCases() {
getRelatedCases({ caseId: this.recordId })
.then(result => {
this.relatedCases = result;
})
.catch(error => {
console.error('Error fetching related cases:', error);
});
}
// -------------------------------------------------------
// Load weather data using imperative Apex call
// -------------------------------------------------------
loadWeather(cityName) {
getWeather({ cityName: cityName })
.then(result => {
try {
const weatherJson = JSON.parse(result);
if (weatherJson.error) {
this.weatherError = 'Weather unavailable: ' + weatherJson.error;
} else {
this.weatherData = {
temp: Math.round(weatherJson.main.temp),
description: weatherJson.weather[0].description,
city: weatherJson.name
};
}
} catch (parseError) {
this.weatherError = 'Could not parse weather data';
}
})
.catch(error => {
this.weatherError = 'Failed to fetch weather';
console.error('Weather error:', error);
});
}
// -------------------------------------------------------
// Handle task subject input change
// -------------------------------------------------------
handleTaskSubjectChange(event) {
this.taskSubject = event.target.value;
}
// -------------------------------------------------------
// Handle create task button click
// -------------------------------------------------------
handleCreateTask() {
if (!this.taskSubject) {
this.taskMessage = 'Please enter a task subject';
return;
}
this.isCreatingTask = true;
this.taskMessage = null;
createFollowUpTask({ caseId: this.recordId, taskSubject: this.taskSubject })
.then(result => {
this.taskMessage = result;
this.isCreatingTask = false;
// Show a success toast notification
this.dispatchEvent(
new ShowToastEvent({
title: 'Success',
message: 'Follow-up task created successfully',
variant: 'success'
})
);
})
.catch(error => {
this.taskMessage = 'Error: ' + error.body.message;
this.isCreatingTask = false;
});
}
// -------------------------------------------------------
// Computed property: returns true if there are related cases
// -------------------------------------------------------
get hasRelatedCases() {
return this.relatedCases && this.relatedCases.length > 0;
}
}
