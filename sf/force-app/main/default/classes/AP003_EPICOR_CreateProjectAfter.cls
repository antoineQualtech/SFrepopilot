public class AP003_EPICOR_CreateProjectAfter {
	@InvocableMethod(label='Create EPICOR Project (After)')
  
    public static void createProjectInvocable(List<String> recIdList) {
      // Invoke the callout asynchronously
      createProject(recIdList[0]);
    }
    
    // Asynchronous method to perform the callout
  	@future(callout=true)
  	@AuraEnabled
  	public static void createProject(Id oppId) {
      Opportunity opp = [ SELECT Id,Description,Amount,TECH_Owner__c,Categorie_de_vente__c,ownerId,Name,Account.Epicor_Customer_Id__c,Account.Epicor_Customer_Num__c,Site__c,Account.Name,Account.billingStreet,Account.billingCity,Account.billingState,Account.billingPostalCode,Account.billingCountry,Company__c,Project_number__c
                     FROM Opportunity WHERE Id = :oppId ];
  
      String description = opp.Description != null ? opp.Description : '';
      String name = opp.Name != null ? opp.Name.substring(0, Math.min(opp.Name.length(), 30)) : '';
      String accName = opp.Account.Name != null ? opp.Account.Name : '';
      Decimal amount = opp.amount != null ? opp.amount : 0;
      String salesManager = opp.TECH_Owner__c != null ? opp.TECH_Owner__c : '';
      String site = opp.Site__c != null ? opp.Site__c : '';
      Decimal custNum = opp.Account.Epicor_Customer_Num__c != null ? opp.Account.Epicor_Customer_Num__c : null;
      Decimal custId = opp.Account.Epicor_Customer_Id__c != null ? opp.Account.Epicor_Customer_Id__c : null;
      String SalesCatID = opp.Categorie_de_vente__c != null ? opp.Categorie_de_vente__c : null;
      string errorMessage = '';  
      string company = opp.Company__c != null ? opp.Company__c : '';
      String projectId = opp.Project_number__c != null ? opp.Project_number__c : '';  
      if(company == 'QA')
      {
      	site = 'PTL';
        opp.Site__c = site;
      }

      Integer count = 0;
      boolean isFinished = false;
        
      while(count <= 5 && isFinished == false)
      {
          try {
            // **GET PROJECT BY ID
            Map<String, Object> dsProjectGet = AP00X_EPICOR_API.callEpicorAPI_Project('Project_Get', '{"projectID": "' + projectId + '"}', opp, '');
            List<Object> projectsGet = (List<Object>) dsProjectGet.get('Project');
            Map<String, Object> projectMapGet = (Map<String, Object>) projectsGet[0];
            
            // ** CHANGE BILL CUSTOMER
            projectMapGet.put('RowMod', 'U');
            String updatedJsonBTcus = JSON.serialize(projectMapGet);
            String bodyBTcus = '{"ipConBTCustNumCustID": "' + custId + '","ds": {"Project": [';
            bodyBTcus += updatedJsonBTcus;
            bodyBTcus += ']}}';
              
            Map<String, Object> dsCustomerBT = AP00X_EPICOR_API.callEpicorAPI_Project('Project_OnChangeConBTCustNumCustID', bodyBTcus, opp, '');
            List<Object> projectsCustomerBT = (List<Object>) dsCustomerBT.get('Project');
            Map<String, Object> projectMapCustomerBT = (Map<String, Object>) projectsCustomerBT[0];
            
            // ** CHANGE SHIP CUSTOMER 
            projectMapCustomerBT.put('RowMod', 'U');
            String updatedJsoncus = JSON.serialize(projectMapCustomerBT);
            String bodycus = '{"ipConCustNumCustID": "' + custId + '","ds": {"Project": [';
            bodycus += updatedJsoncus;
            bodycus += ']}}';
              
            Map<String, Object> dsCustomer = AP00X_EPICOR_API.callEpicorAPI_Project('Project_OnChangeConCustNumCustID', bodycus, opp, '');
            List<Object> projectsCustomer = (List<Object>) dsCustomer.get('Project');
            Map<String, Object> projectMapCustomer = (Map<String, Object>) projectsCustomer[0];
           
            // ** UPDATE PROJECT 
            projectMapCustomer.put('RowMod', 'U'); 
            String updatedJsonStringForUpdate2 = JSON.serialize(projectMapCustomer);
            String updateBody2 = '{"ds": {"Project": [';
            updateBody2 += updatedJsonStringForUpdate2;
            updateBody2 += ']}}';
            Map<String, Object> dsUpdate2 = AP00X_EPICOR_API.callEpicorAPI_Project('Project_Update', updateBody2, opp, '');
            List<Object> projectsUpdate2 = (List<Object>) dsUpdate2.get('Project');
            Map<String, Object> projectMapUpdate2 = (Map<String, Object>) projectsUpdate2[0];
    
            update opp;
              
            isFinished = true;
          } 
          catch(Exception e) {
            System.debug('The following HTTP request exception has occurred: ' + e.getMessage());
              
            if(count == 5)
            	update opp;
          }
          count = count + 1;
      }
    }
}