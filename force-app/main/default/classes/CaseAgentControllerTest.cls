@isTest
public class CaseAgentControllerTest {
// -------------------------------------------------------
// MOCK CLASS FOR HTTP CALLOUT
// -------------------------------------------------------
// Salesforce does not allow real HTTP callouts in test classes
// We create a mock that simulates the API response
private class MockHttpResponse implements HttpCalloutMock {
public HTTPResponse respond(HTTPRequest request) {
HTTPResponse response = new HTTPResponse();
response.setStatusCode(200);
response.setBody('{"weather":[{"description":"clear
sky"}],"main":{"temp":22.5},"name":"London"}');
return response;
}
}
// -------------------------------------------------------
// TEST SETUP: Create test data once for all test methods
// -------------------------------------------------------
@testSetup
static void setupTestData() {
// Create a test Account
Account testAccount = new Account();
testAccount.Name = 'Test Company Ltd';
testAccount.Phone = '555-1234';
testAccount.Industry = 'Technology';
insert testAccount;
// Create a test Case linked to the Account
Case testCase = new Case();
testCase.Subject = 'Test Refund Request';
testCase.Status = 'New';
testCase.Priority = 'High';
testCase.AccountId = testAccount.Id;
testCase.Customer_City__c = 'London';
insert testCase;
// Create a second case for the same account to test related cases
Case secondCase = new Case();
secondCase.Subject = 'Second Test Case';
secondCase.Status = 'New';
secondCase.AccountId = testAccount.Id;
insert secondCase;
}
// -------------------------------------------------------
// TEST 1: Test getCaseDetails method
// -------------------------------------------------------
@isTest
static void testGetCaseDetails() {
// Get the test case we created in setup
Case testCase = [SELECT Id FROM Case WHERE Subject = 'Test Refund Request'
LIMIT 1];
Test.startTest();
Map<String, Object> result = CaseAgentController.getCaseDetails(testCase.Id);
Test.stopTest();
// Assert that the result contains the expected values
System.assertNotEquals(null, result, 'Result should not be null');
System.assertEquals('Test Refund Request', result.get('subject'), 'Subject
should match');
System.assertEquals('Test Company Ltd', result.get('accountName'), 'Account
name should match');
System.assertEquals('London', result.get('customerCity'), 'City should match');
}
// -------------------------------------------------------
// TEST 2: Test getRelatedCases method
// -------------------------------------------------------
@isTest
static void testGetRelatedCases() {
Case testCase = [SELECT Id FROM Case WHERE Subject = 'Test Refund Request'
LIMIT 1];
Test.startTest();
List<Case> relatedCases = CaseAgentController.getRelatedCases(testCase.Id);
Test.stopTest();
// We created one other case for the same account so we expect 1 result
System.assertEquals(1, relatedCases.size(), 'Should return 1 related case');
System.assertEquals('Second Test Case', relatedCases[0].Subject, 'Subject
should match');
}
// -------------------------------------------------------
// TEST 3: Test getWeather method with mock HTTP response
// -------------------------------------------------------
@isTest
static void testGetWeather() {
// Set the mock HTTP callout handler
Test.setMock(HttpCalloutMock.class, new MockHttpResponse());
Test.startTest();
String weatherResult = CaseAgentController.getWeather('London');
Test.stopTest();
// The result should contain weather data from our mock response
System.assertNotEquals(null, weatherResult, 'Weather result should not be
null');
System.assert(weatherResult.contains('London'), 'Result should contain city
name');
}
// -------------------------------------------------------
// TEST 4: Test createFollowUpTask method
// -------------------------------------------------------
@isTest
static void testCreateFollowUpTask() {
Case testCase = [SELECT Id FROM Case WHERE Subject = 'Test Refund Request'
LIMIT 1];
Test.startTest();
String result = CaseAgentController.createFollowUpTask(testCase.Id, 'Follow up
with customer');
Test.stopTest();
// Verify the task was created
System.assertEquals('Task created successfully', result, 'Should return success
message');
// Query the task to confirm it exists in the database
List<Task> tasks = [SELECT Id, Subject, WhatId FROM Task WHERE WhatId =
:testCase.Id];
System.assertEquals(1, tasks.size(), 'One task should have been created');
System.assertEquals('Follow up with customer', tasks[0].Subject, 'Task subject
should match');
}
}
