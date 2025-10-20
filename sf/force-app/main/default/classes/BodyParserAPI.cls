public class BodyParserAPI {
    
    
    public static Map<String, Object> callEpicorBodyParser(string endpoint, string oldData, string newData, string sourceSystem,string DestinationSystem, string sourceSFObject) {
        string errorMessage = '';
        string company = 'GLB';
        string site = 'MfgSys';
        
        //EPICOR_Api__mdt apiSettings = getApiSettings(endpoint);
        HTTPResponse result = sendAPIRequest(endpoint, company, site);
         


        return new Map<String, Object>();
        /*if (result.getStatusCode() < 200 || result.getStatusCode() >= 300) 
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
        return ds;*/
        
    }
    public static HttpResponse sendAPIRequest(string endpoint, string company, string site) {
        EPICOR_Token__c tokenInfos = [SELECT Access_Token__c FROM EPICOR_Token__c LIMIT 1];
        string httpMethod = 'POST';
        string xAPIKey = 'kEcTYTqXn4sKi20uctfbqsTEETbrqCyEUfmXiYbA8RPbJ';
        string company = 'QS';
        
        string endpoint = 'https://qbcdeverpapp.qualtech.ca/erppilot/api/v2/efx/'+company+'/SFSynchroniser/BodyParser';
        string bearer = '';
        
        /*Http http = new Http();
        HttpRequest request = new HttpRequest();
        request.setEndpoint(endpoint);
        request.setMethod(httpMethod);
        request.setHeader('Accept', 'application/json');
        request.setHeader('x-api-key', xAPIKey);
        request.setHeader('Content-Type', 'application/json');
        request.setHeader('Authorization', 'Bearer ' + tokenInfos.Access_Token__c);
        request.setHeader('CallSettings', '{"Company": "' + company + '", "Plant": "' + site + '"}');
        request.setTimeout(120000);
        request.setBody(body);*/
        
        /*System.debug('Company: ' + company);
        System.debug('Plant: ' + site);
        System.debug('Endpoint: ' + finalEndpoint);
        System.debug('Method: ' + apiSettings.Method_Type__c);
        System.debug('Body: ' + body);
        
        HttpResponse result = http.send(request);
        
        System.debug('HTTP Status Code: ' + result.getStatusCode());
        System.debug('HTTP Status Message: ' + result.getStatus());
        System.debug('Response: ' + result.getBody());*/
		HttpResponse result = null;        
        return result;
    }

}