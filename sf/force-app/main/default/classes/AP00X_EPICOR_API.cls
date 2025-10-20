public class AP00X_EPICOR_API {

    public static HttpResponse sendAPIRequest(string endpoint, string body, string company, string site) {
        EPICOR_Token__c tokenInfos = [SELECT Access_Token__c FROM EPICOR_Token__c LIMIT 1];
        EPICOR_Api__mdt apiSettings = getApiSettings(endpoint);
        
        string finalEndpoint = apiSettings.Endpoint__c;
        finalEndpoint = finalEndpoint.replace('odata/QS', 'odata/' + company);
        
        Http http = new Http();
        HttpRequest request = new HttpRequest();
        request.setEndpoint(finalEndpoint);
        request.setMethod(apiSettings.Method_Type__c);
        request.setHeader('Accept', 'application/json');
        request.setHeader('x-api-key', apiSettings.x_api_key__c);
        request.setHeader('Content-Type', 'application/json');
        request.setHeader('Authorization', 'Bearer ' + tokenInfos.Access_Token__c);
        request.setHeader('CallSettings', '{"Company": "' + company + '", "Plant": "' + site + '"}');
        request.setTimeout(120000);
        request.setBody(body);
        
        System.debug('Company: ' + company);
        System.debug('Plant: ' + site);
        System.debug('Endpoint: ' + finalEndpoint);
        System.debug('Method: ' + apiSettings.Method_Type__c);
        System.debug('Body: ' + body);
        
        HttpResponse result = http.send(request);
        
        System.debug('HTTP Status Code: ' + result.getStatusCode());
        System.debug('HTTP Status Message: ' + result.getStatus());
        System.debug('Response: ' + result.getBody());
        
        return result;
    }   
    
	public static Map<String, Object> callEpicorAPI_Project(string endpoint, string body, Opportunity opp, string oldStageName) {
        string errorMessage = '';
        string company = opp.Company__c != null ? opp.Company__c : '';
        string site = opp.Site__c != null ? opp.Site__c : '';
        
        EPICOR_Api__mdt apiSettings = getApiSettings(endpoint);
        HTTPResponse result = sendAPIRequest(endpoint, body, company, site);
        if (result.getStatusCode() < 200 || result.getStatusCode() >= 300) 
        {
          Map<String, Object> responseMapError = (Map<String, Object>) JSON.deserializeUntyped(result.getBody());
          if (responseMapError.containsKey('ErrorMessage')) {
              errorMessage = (String) responseMapError.get('ErrorMessage');
              System.debug('ErrorMessage: ' + errorMessage);
          } 
          else {
              System.debug('ErrorMessage not found in the response.');
          }
          
          if(oldStageName != '')
          	sendEmailClose(errorMessage, opp.Id, oldStageName);
        }
        
        opp.API_Status__c = String.ValueOf(result.getStatusCode());
        opp.API_Message__c = result.getStatus() + ' ' + errorMessage;
        
        Map<String, Object> ds = null;
        Map<String, Object> responseJSON = (Map<String, Object>) JSON.deserializeUntyped(result.getBody());
        if(apiSettings.Method_Type__c == 'GET') {
           ds = (Map<String, Object>) responseJSON.get('returnObj');
        }
        else {    
            Map<String, Object> parameters = (Map<String, Object>) responseJSON.get('parameters');
            ds = (Map<String, Object>) parameters.get('ds');
        }
        return ds;
    }
    
    public static Map<String, Object> callEpicorAPI_Contact(string endpoint, string body, Contact cnt) {
        string errorMessage = '';
    	string company = 'GLB';
        string site = 'MfgSys';
        
        EPICOR_Api__mdt apiSettings = getApiSettings(endpoint);
       	HTTPResponse result = sendAPIRequest(endpoint, body, company, site);
        if (result.getStatusCode() < 200 || result.getStatusCode() >= 300) 
        {
          Map<String, Object> responseMapError = (Map<String, Object>) JSON.deserializeUntyped(result.getBody());
          if (responseMapError.containsKey('ErrorMessage')) {
              errorMessage = (String) responseMapError.get('ErrorMessage');
              System.debug('ErrorMessage: ' + errorMessage);
          } 
          else {
              System.debug('ErrorMessage not found in the response.');
          }
        }
        
        cnt.API_Status__c = String.ValueOf(result.getStatusCode());
        cnt.API_Message__c = result.getStatus() + ' ' + errorMessage;
        
        Map<String, Object> ds = null;
        Map<String, Object> responseJSON = (Map<String, Object>) JSON.deserializeUntyped(result.getBody());
        Map<String, Object> parameters = (Map<String, Object>) responseJSON.get('parameters');
        ds = (Map<String, Object>) parameters.get('ds');
        return ds;
    }
    
    public static Map<String, Object> callEpicorAPI_Customer(string endpoint, string body, Account acc) {
        string errorMessage = '';
    	string company = 'GLB';
        string site = 'MfgSys';
        
        EPICOR_Api__mdt apiSettings = getApiSettings(endpoint);
        HTTPResponse result = sendAPIRequest(endpoint, body, company, site);
        if (result.getStatusCode() < 200 || result.getStatusCode() >= 300) 
        {
          Map<String, Object> responseMapError = (Map<String, Object>) JSON.deserializeUntyped(result.getBody());
          if (responseMapError.containsKey('ErrorMessage')) {
              errorMessage = (String) responseMapError.get('ErrorMessage');
              System.debug('ErrorMessage: ' + errorMessage);
          } 
          else {
              System.debug('ErrorMessage not found in the response.');
          }
        }
        
        acc.API_Status__c = String.ValueOf(result.getStatusCode());
        acc.API_Message__c = result.getStatus() + ' ' + errorMessage;
        
        Map<String, Object> ds = null;
        Map<String, Object> responseJSON = (Map<String, Object>) JSON.deserializeUntyped(result.getBody());
        Map<String, Object> parameters = (Map<String, Object>) responseJSON.get('parameters');
        ds = (Map<String, Object>) parameters.get('ds');
        return ds;
    }
    
    public static Map<String, Object> callEpicorAPI_Country(string endpoint, string body) {
        string errorMessage = '';
    	string company = 'QS';
        string site = 'QBC';
        
        EPICOR_Api__mdt apiSettings = getApiSettings(endpoint);
        HTTPResponse result = sendAPIRequest(endpoint, body, company, site);
        if (result.getStatusCode() < 200 || result.getStatusCode() >= 300) 
        {
          Map<String, Object> responseMapError = (Map<String, Object>) JSON.deserializeUntyped(result.getBody());
          if (responseMapError.containsKey('ErrorMessage')) {
              errorMessage = (String) responseMapError.get('ErrorMessage');
              System.debug('ErrorMessage: ' + errorMessage);
          } 
          else {
              System.debug('ErrorMessage not found in the response.');
          }
        }
        
        Map<String, Object> ds = null;
        Map<String, Object> responseJSON = (Map<String, Object>) JSON.deserializeUntyped(result.getBody());
        if(apiSettings.Method_Type__c == 'GET') {
           ds = (Map<String, Object>) responseJSON.get('returnObj');
        }
        return ds;
    }
    
    public static Map<String, Object> callEpicorAPI_Event(string endpoint, string body) {
        string errorMessage = '';
    	string company = 'QS';
        string site = 'QBC';
        
        EPICOR_Api__mdt apiSettings = getApiSettings(endpoint);
       	HTTPResponse result = sendAPIRequest(endpoint, body, company, site);
        if (result.getStatusCode() < 200 || result.getStatusCode() >= 300) 
        {
          Map<String, Object> responseMapError = (Map<String, Object>) JSON.deserializeUntyped(result.getBody());
          if (responseMapError.containsKey('ErrorMessage')) {
              errorMessage = (String) responseMapError.get('ErrorMessage');
              System.debug('ErrorMessage: ' + errorMessage);
          } 
          else {
              System.debug('ErrorMessage not found in the response.');
          }
        }
        
        Map<String, Object> ds = null;
        Map<String, Object> responseJSON = (Map<String, Object>) JSON.deserializeUntyped(result.getBody());
        Map<String, Object> parameters = (Map<String, Object>) responseJSON.get('parameters');
        ds = (Map<String, Object>) parameters.get('ds');
        return ds;
    }
    
    public static EPICOR_Api__mdt getApiSettings(String apiSettingsToRetrieve) {
      return EPICOR_Api__mdt.getInstance(apiSettingsToRetrieve);
    }
    
    // Method to send a custom notification
  	public static void sendEmailClose(String message,Id oppId,String oldStageName) {
        CustomNotificationType cnType = [      SELECT Id  FROM CustomNotificationType  WHERE DeveloperName = 'Close_Project'  ];
    
        Opportunity opp = [SELECT Id,Project_number__c FROM Opportunity WHERE Id = :oppId LIMIT 1];
    
        Id userId = Userinfo.getUserId();
        boolean isFrench = UserInfo.getLanguage() == 'fr' ? true : false;
        String body = isFrench ? 'Erreur: ' + message : 'Error: ' + message;
        //String title = isFrench ? 'Le projet "' + opp.Project_number__c +'" est revenu à l’étape "'+ oldStageName +'" car il y a eu une erreur à la mise à jour du statut dans Epicor.' : 'The project “' + opp.Project_number__c + '” has returned to the stage “' + oldStageName + '” because there was an error updating the status in Epicor.';
		String title = isFrench ? 'ERREUR - Le statut du projet "' + opp.Project_number__c +'" ne sera pas à jour dans Epicor.' : 'ERROR - The status of the project “' + opp.Project_number__c + '” cannot be updated in Epicor.';       
        System.debug('title****' + title);
    
        Messaging.CustomNotification customNotificationObj = new Messaging.CustomNotification();
        customNotificationObj.setBody(body);
        customNotificationObj.setTitle(title);
        customNotificationObj.setNotificationTypeId(cnType.id);
        customNotificationObj.setSenderId(userId);
        customNotificationObj.setTargetId(oppId);
        customNotificationObj.send(new Set<String>{ userId });
    
        opp.API_Message__c = message;
        //opp.stageName = oldStageName;
        update opp;
      }
}