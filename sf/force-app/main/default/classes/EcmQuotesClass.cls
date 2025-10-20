public class EcmQuotesClass {
    
    private List<Map<String, Object>> testValue;
    private String testSetValue;
    
    public EcmQuotesClass(){
    }

    @AuraEnabled
    public static List<Map<String, Object>> getQuotes(Id projectId){

        List<Map<String, Object>> quotes = new List<Map<String, Object>>();

        Opportunity project = null;
        try {
            List<Opportunity> projectList = [SELECT Id, Project_number__c FROM Opportunity WHERE Id = :projectId LIMIT 1];
            if (!projectList.isEmpty()) {
                project = projectList[0];
            } else {
                System.debug('Pas de projet trouvé: ' + projectId);
            }
        } catch (Exception ex) {
            System.debug('Erreur Pas de projet trouvé: ' + ex.getMessage());
        }

        if(project!=null){

            String projectNumber = project.Project_number__c;
            Map<String, Object> body = new  Map<String, Object>();
            body.put('ProjectID', projectNumber);
            String jsonBody = JSON.serialize(body);
            System.debug('jsonBody : '+jsonBody);
            HttpResponse httpGet = AP00X_EPICOR_API.sendAPIRequest('Epicor_GetQuotes', jsonBody, 'QS', 'QBC');
            System.debug('Get body : '+httpGet.getBody());
            String message = httpGet.getStatusCode() + ' ' + httpGet.getStatus();
            System.debug('Get msg : '+message);


            Map<String, Object> parsedResponse = (Map<String, Object>) JSON.deserializeUntyped(httpGet.getBody());
            if (parsedResponse.containsKey('output')) {
                Map<String, Object> output = (Map<String, Object>) parsedResponse.get('output');
                if (output.containsKey('Table1')) {
                    List<Object> table1 = (List<Object>) output.get('Table1');

                        for (Object obj : table1) {
                            quotes.add((Map<String, Object>) obj);
                        }
                }
            }

            //permet de voir tous les valeurs
            quotes = replaceNullValues(quotes);

            //reordonne le quote data
            quotes = reorderMaps(quotes);
        }

        System.debug('Dict: '+quotes);
        
        return quotes;
    }

    //reordonne les maps dans la liste afin que les champs cachés soient en premier 
    public static List<Map<String, Object>> reorderMaps(List<Map<String, Object>> inputList){
        Set<String> headersToShowEnOrdre = new Set<String>{'Calculated_PartNum', 'Calculated_LineDesc', 'UDCodes_CodeDesc','ProjectMain_UD_SFStatus_c','Calculated_Success','Calculated_Status'};

        List<Map<String, Object>> newQuotes = new List<Map<String, Object>>();

        for (Map<String, Object> mapItem : inputList) {
            if (mapItem != null) {

                Map<String, Object> newMap = new Map<String, Object>();

                //recréer le json en orde
                for (String key : mapItem.keySet()) {
                    if (headersToShowEnOrdre.contains(key)) {
                        newMap.put(key, mapItem.get(key));
                    }
                }

                //ajoute les champs pour l'association à la fin
                newMap.put('ProjectMain_Company', mapItem.get('ProjectMain_Company'));
                newMap.put('Calculated_QuoteNum', mapItem.get('Calculated_QuoteNum'));
                newMap.put('Calculated_QuoteLine', mapItem.get('Calculated_QuoteLine'));
                newMap.put('ProjectMain_ProjectID', mapItem.get('ProjectMain_ProjectID'));
                newMap.put('Calculated_QuoteType', mapItem.get('Calculated_QuoteType'));
                newMap.put('Calculated_Type', mapItem.get('Calculated_Type'));

                newQuotes.add(newMap);
            }
        }

        

        return newQuotes;
    }

    //permet de remplacer les valeurs null dans les obj par '' sinon les attributs ne se rendent pas au front  
    public static List<Map<String, Object>> replaceNullValues(List<Map<String, Object>> inputList) {
        if (inputList == null) {
            return new List<Map<String, Object>>();
        }
        
        for (Map<String, Object> mapItem : inputList) {
            if (mapItem != null) {
                for (String key : mapItem.keySet()) {
                    if (mapItem.get(key) == null) {
                        mapItem.put(key, '');
                    }
                }
            }
        }
        return inputList;
    }

    @AuraEnabled
    public static List<Map<String,String>> getStatusList(){
        List<Map<String,String>> json = new List<Map<String,String>>();
        System.debug('Get status list ');
        json.add(new Map<String,String>{'label' => 'Won', 'value' => 'W'});
        json.add(new Map<String,String>{'label' => 'Lost', 'value' => 'L'});
        json.add(new Map<String,String>{'label' => 'Quotation Completed', 'value' => 'QC'});
        json.add(new Map<String,String>{'label' => 'Cancelled', 'value' => 'C'});
        json.add(new Map<String,String>{'label' => 'Revision', 'value' => 'Revision'});

        return json;
    }

    @AuraEnabled
    public static List<Map<String,Object>> getSuccessRate(){
        List<Map<String,Object>> json = new List<Map<String,Object>>();
        System.debug('Get status list ');
        json.add(new Map<String,Object>{'label' => '0%', 'value' => '0'});
        json.add(new Map<String,Object>{'label' => '10%', 'value' => '10'});
        json.add(new Map<String,Object>{'label' => '40%', 'value' => '40'});
        json.add(new Map<String,Object>{'label' => '80%', 'value' => '80'});
        json.add(new Map<String,Object>{'label' => '90%', 'value' => '90'});
        json.add(new Map<String,Object>{'label' => '100%', 'value' => '100'});

        return json;
    }

    @AuraEnabled
    public static string updateQuotes(List <Map<String, Object>> quoteInfo){
        String message ='';
        Integer status = 0;

        for (String key : quoteInfo[0].keySet()) {
            Object value = quoteInfo[0].get(key);
            
            message += key + ': ' + value + '\n'; 
        }

        System.debug('Dict: '+message);

        String jsonString = JSON.serialize(quoteInfo);
        Map<String, Object> body = new  Map<String, Object>();
        body.put('StrData', jsonString);
        String jsonBody = JSON.serialize(body);
        // POST () if statut = 200 
        HttpResponse dsUpdate = AP00X_EPICOR_API.sendAPIRequest('Epicor_UpdateQuotes', jsonBody, 'QS', 'QBC');

        message = dsUpdate.getStatusCode() + ' ' + dsUpdate.getStatus();
        System.debug('Post msg : '+message);
        // message = 'error'

        if(dsUpdate.getStatusCode() == 200){
            message = 'Success'; 

        }else{
            message = 'error'; 
        }

        return message ;
    }
}