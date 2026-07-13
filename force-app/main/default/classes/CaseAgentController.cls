public with sharing class CaseAgentController {
// -------------------------------------------------------
// METHOD 1: Get Case Details with Related Account Info
// -------------------------------------------------------
@AuraEnabled(cacheable=true)
public static Map<String, Object> getCaseDetails(Id caseId) {
// Query the Case record and its related Account in one SOQL call
Case caseRecord = [
SELECT Id, CaseNumber, Subject, Status, Priority,
Customer_City__c,
Account.Name, Account.Phone, Account.Industry,
Account.BillingCity
FROM Case
WHERE Id = :caseId
WITH SECURITY_ENFORCED
LIMIT 1
];
// Put the results in a Map so the LWC can access them easily
Map<String, Object> result = new Map<String, Object>();
result.put('caseNumber', caseRecord.CaseNumber);
result.put('subject', caseRecord.Subject);
result.put('status', caseRecord.Status);
result.put('priority', caseRecord.Priority);
result.put('customerCity', caseRecord.Customer_City__c);
result.put('accountName', caseRecord.Account != null ? caseRecord.Account.Name
: 'No Account');
result.put('accountPhone', caseRecord.Account != null ?
caseRecord.Account.Phone : 'N/A');
result.put('accountIndustry', caseRecord.Account != null ?
caseRecord.Account.Industry : 'N/A');
return result;
}
// -------------------------------------------------------
// METHOD 2: Get Other Open Cases for the Same Account
// -------------------------------------------------------
@AuraEnabled(cacheable=true)
public static List<Case> getRelatedCases(Id caseId) {
// First find the AccountId of the current case
Case currentCase = [SELECT AccountId FROM Case WHERE Id = :caseId LIMIT 1];
// If no account is linked, return an empty list
if (currentCase.AccountId == null) {
return new List<Case>();
}
// Query for other open cases linked to the same account
// We exclude the current case using Id != :caseId
List<Case> relatedCases = [
SELECT Id, CaseNumber, Subject, Status, Priority, CreatedDate
FROM Case
WHERE AccountId = :currentCase.AccountId
AND Id != :caseId
AND IsClosed = false
WITH SECURITY_ENFORCED
ORDER BY CreatedDate DESC
LIMIT 5
];
return relatedCases;
}
// -------------------------------------------------------
// METHOD 3: Get Weather from OpenWeatherMap API
// -------------------------------------------------------
@AuraEnabled
public static String getWeather(String cityName) {
// Check if city name is provided
if (String.isBlank(cityName)) {
return '{"error": "No city provided"}';
}
// REPLACE THIS WITH YOUR ACTUAL API KEY FROM OPENWEATHERMAP
String apiKey = 'YOUR_OPENWEATHERMAP_API_KEY_HERE';
// Build the API URL
String endpoint = 'https://api.openweathermap.org/data/2.5/weather?q='
+ EncodingUtil.urlEncode(cityName, 'UTF-8')
+ '&appid=' + apiKey
+ '&units=metric';
// Create the HTTP request
Http http = new Http();
HttpRequest request = new HttpRequest();
request.setEndpoint(endpoint);
request.setMethod('GET');
request.setTimeout(10000);
try {
// Send the request and get the response
HttpResponse response = http.send(request);
// Check if the response was successful (status code 200 means OK)
if (response.getStatusCode() == 200) {
return response.getBody();
} else {
return '{"error": "API call failed with status: ' +
response.getStatusCode() + '"}';
}
} catch (Exception e) {
return '{"error": "' + e.getMessage() + '"}';
}
}
// -------------------------------------------------------
// METHOD 4: Create a Follow-up Task
// -------------------------------------------------------
@AuraEnabled
public static String createFollowUpTask(Id caseId, String taskSubject) {
try {
// Create a new Task record linked to the case
Task newTask = new Task();
newTask.Subject = taskSubject;
newTask.WhatId = caseId;
newTask.Status = 'Not Started';
newTask.Priority = 'High';
newTask.ActivityDate = Date.today().addDays(1);
newTask.OwnerId = UserInfo.getUserId();
// Insert the task into Salesforce
insert newTask;
return 'Task created successfully';
} catch (Exception e) {
throw new AuraHandledException('Error creating task: ' + e.getMessage());
}
}
}