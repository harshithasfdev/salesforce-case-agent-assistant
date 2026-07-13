# Smart Case Agent Assistant
A Lightning Web Component for Salesforce Service Cloud that gives customer
service agents a unified view of customer information directly on the Case record page.
## What It Does
- Displays related Account information (name, phone, industry) from the linked Account
- Shows all other open Cases for the same Account so agents see the full picture
- Fetches real-time weather data for the customer city using OpenWeatherMap REST API
- Provides a one-click Follow-up Task creation button linked to the Case
## Technologies Used
- Apex Classes with SOQL queries and relationship queries
- Apex HTTP Callout to OpenWeatherMap REST API
- Lightning Web Components (LWC) with @wire, @api, @track decorators
- Apex Unit Test Class with Mock HTTP Callout (80%+ code coverage)
- Lightning App Builder for deployment to Case record page
## Files
- CaseAgentController.cls: Apex backend with 4 methods for data fetching and task
creation
- CaseAgentControllerTest.cls: Unit test class with 4 tests and mock HTTP callout
- caseAgentAssistant.html: LWC template with conditional rendering and list iteration
- caseAgentAssistant.js: LWC JavaScript with wire service and imperative Apex calls
- caseAgentAssistant.css: Component styles using SLDS design tokens
## Setup
1. Sign up for a free OpenWeatherMap API key at openweathermap.org
2. Replace YOUR_OPENWEATHERMAP_API_KEY_HERE in CaseAgentController.cls with your key
3. Add openweathermap.org to Salesforce Remote Site Settings
4. Deploy all files to your Salesforce org
5. Add the caseAgentAssistant component to the Case record page using Lightning App
Builder
6. Add a Customer City value to a Case record and open it to see the component in action
## Author
Harshitha Pattela | Salesforce Administrator and Developer
LinkedIn: [www.linkedin.com/in/harshitha-pattela]
