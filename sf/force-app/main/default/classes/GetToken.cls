public with sharing class GetToken {
    @future(callout=true)
    public static void getToken(){
    EPICOR_Token__c tokenInfos = [SELECT Access_Token__c FROM EPICOR_Token__c LIMIT 1]; 
    System.debug('tokenInfos ' + tokenInfos);

    EPICOR_Token_Setting__mdt tokenSettings = getApiSettings('Token');

    System.debug('endpoint ' + tokenSettings.Endpoint__c);
    System.debug('Method_Type__c ' + tokenSettings.Method_Type__c);

    String credentials = tokenSettings.Username__c + ':' + tokenSettings.Password__c;
    String encodedCredentials = 'Basic ' + EncodingUtil.base64Encode(Blob.valueOf(credentials));

    Http http = new Http();
    HttpRequest req = new HttpRequest();
    req.setEndpoint(tokenSettings.Endpoint__c);
    req.setMethod(tokenSettings.Method_Type__c);
    req.setHeader('Accept', 'application/json');
    req.setHeader('Content-Type', 'application/json');
    req.setHeader('Content-Length', '0');
    req.setHeader('Authorization', encodedCredentials);

    HttpResponse resultRaw = http.send(req);
    if (resultRaw.getStatusCode() == 200) {
      String responseBody = resultRaw.getBody();
      Map<String, Object> result = (Map<String, Object>) JSON.deserializeUntyped(responseBody);

      // Extract the access token
      if (result.containsKey('AccessToken')) {
        String accessToken = (String) result.get('AccessToken');

 
         tokenInfos.Access_Token__c = accessToken;
         update tokenInfos;

       

        System.debug('Access Token: ' + accessToken);
          update tokenInfos;
      } else {
          System.debug('Access token not found in the response.');
      }
  }
}

public static EPICOR_Token_Setting__mdt getApiSettings(String apiSettingsToRetrieve) {
    return EPICOR_Token_Setting__mdt.getInstance(apiSettingsToRetrieve);
  }


}