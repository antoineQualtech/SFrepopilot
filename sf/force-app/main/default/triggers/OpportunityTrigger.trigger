trigger OpportunityTrigger on Opportunity (before insert,before update , after Update) 
{
 
         static Boolean isTriggerRunning = false;
 
          Boolean  oppTriggerOn = [SELECT Id,Opportunity__c  FROM Opp_Trigger_Switch__c LIMIT 1 ].Opportunity__c;
 
          if(oppTriggerOn)
          {
              if(trigger.isInsert && trigger.isBefore)
              {
                  for (Opportunity opp : Trigger.new) 
                  {
                    System.debug('opp.Categorie_de_vente__c !!! ' + opp.Categorie_de_vente__c);
                    opp.CloseDate = opp.CloseDate == null ? Date.today() : opp.CloseDate;
                    opp.Amount = opp.Amount == null ? 0 : opp.Amount;
                    opp.Epicor_Project_Status__c = opp.Epicor_Project_Status__c == null ? 'Opportunity' : opp.Epicor_Project_Status__c;
                    opp.Opportunity_Value__c = opp.Opportunity_Value__c == null ? 0 : opp.Opportunity_Value__c;
                    opp.Categorie_de_vente__c = opp.Categorie_de_vente__c == null ? 'OT' : opp.Categorie_de_vente__c;
                    opp.Segment__c = opp.Segment__c == null ? 'TAN' : opp.Segment__c;
                    System.debug('opp.Categorie_de_vente__c  AFTER!!! ' + opp.Categorie_de_vente__c);

                    String ownerCode = [SELECT Alias FROM User WHERE Id =: UserInfo.getUserId()].Alias;
                    opp.TECH_Owner__c = opp.Project_number__c == null ? ownerCode : opp.TECH_Owner__c;
                    opp.StageName = 'Suspect';
        
                    // Set stage name based on project status
                    if (opp.Epicor_Project_Status__c == 'Inactive' || opp.Epicor_Project_Status__c == 'Deleted') {
                        opp.StageName = 'Lost';
                    } else if (opp.Epicor_Project_Status__c == 'Order') {
                        opp.StageName = 'Won';
                    } 
                    
                    /*Boolean creditHold = false;
                    if(opp.Account != null) //Ça n'entre jamais dans ce if
                    {
                        String accountID = [SELECT Account.Id FROM Opportunity WHERE Id = :opp.Id].Account.Id;
                        System.debug('Account ID: ' + accountID );
                        if(accountID != null && accountID != '')
                        {
                            creditHold = [SELECT Credit_Hold__c FROM Account WHERE Id = :accountID ].Credit_Hold__c;
                        }
                    }
        
                    if(creditHold  == true)
                        opp.credit_check__c = false;
                    else
                        opp.credit_check__c = true;*/

                    // Set synchronization fields
                    if (opp.Project_number__c != null) {
                        opp.Syncronized__c = true;
                        opp.API_Message__c = 'OK';
                        opp.API_Status__c = '200';
                    }
                }
            }

            if(trigger.isUpdate && trigger.isBefore)
            {
                for (Opportunity opp : Trigger.new) 
                {
                    String opportunityID = opp.Id;
                    Boolean validSoldTo = true;
                    Boolean creditHold = false;
                    if(opportunityID != null && opportunityID  != '')
                    {
                        String accountID = [SELECT Account.Id FROM Opportunity WHERE Id = :opp.Id].Account.Id;
                        if(accountID != null && accountID != '')
                        {
                            validSoldTo = [SELECT Q_Valid_Sold_To__c FROM Account WHERE Id = :accountID ].Q_Valid_Sold_To__c;
                            creditHold  = [SELECT Credit_Hold__c FROM Account WHERE Id = :accountID ].Credit_Hold__c;
                        }
                    }
          
                    // Check if the Epicor_Project_Status__c has changed
                    if (opp.Epicor_Project_Status__c != null  && opp.Epicor_Project_Status__c != Trigger.oldMap.get(opp.Id).Epicor_Project_Status__c) 
                    {
                     if (opp.Epicor_Project_Status__c == 'Order') {
                        opp.StageName = 'Won';
                     } else if (opp.Epicor_Project_Status__c == 'Inactive' || opp.Epicor_Project_Status__c == 'Deleted') {
                        opp.StageName = 'Lost';
                     } else {
                        String oldStatus = Trigger.oldMap.get(opp.Id).Epicor_Project_Status__c;
                        if (oldStatus == 'Order' || oldStatus == 'Deleted' || oldStatus == 'Inactive') {
                            opp.StageName = 'Suspect';
                        }
                     }
                    }
                    
                    /*if(opp.credit_check__c == true && creditHold == true)
                    {
                        String errorMessage = '';
                        if(opp.ID_Decision_Maker__c == null)
                            errorMessage   = 'Le champs Main Contact doit être rempli / The Main Contact field must be completed';
                            
                        if(errorMessage != '')
                        {
                            Trigger.new[0].addError(errorMessage);
                        }
                    }*/
                    
                    if(opp.StageName == 'Won' && validSoldTo == false)
                    {
                        String errorMessage = 'Le client n\'est pas valide. Il faut faire une enquête de crédit avant de changer le statut / The client is invalid. You must do a credit check before changing your status';
                        
                        /*Id typeId = [SELECT Id FROM CustomNotificationType WHERE DeveloperName = 'Credit_Hold_on_Account'].Id;
                        Messaging.CustomNotification notification = new Messaging.CustomNotification();
                        notification.setBody('Error');
                        notification.setTitle(errorMessage);
                        notification.setSenderId(Userinfo.getUserId());
                        notification.setNotificationTypeId(typeId);
                        notification.setTargetId(opp.Id);
                        notification.send(new Set<String> { Userinfo.getUserId() });*/
                        
                        Trigger.new[0].addError(errorMessage);
                    }
 
                    if (opp.Categorie_de_vente__c == '' || opp.Categorie_de_vente__c == null) {
                        opp.Categorie_de_vente__c = Trigger.oldMap.get(opp.Id).Categorie_de_vente__c;
                    }

 

                    if (isTriggerRunning) {
                        return;
                    }

                    isTriggerRunning = true;

                    try 
                    {
                        Opportunity oldOpp = Trigger.oldMap.get(opp.Id);

 
                        if (opp.Tech_Owner__c != oldOpp.Tech_Owner__c) 
                        {
                            List<User> techOwnerUserList = [SELECT Id FROM User WHERE Alias = :opp.Tech_Owner__c LIMIT 1];
                            User techOwnerUser = techOwnerUserList.isEmpty() ? null : techOwnerUserList[0];
 
                            if (techOwnerUser == null) {
                                techOwnerUser = [SELECT Id FROM User WHERE Alias = 'NONE' LIMIT 1];
                            }
    
                            if (techOwnerUser != null && opp.OwnerId != techOwnerUser.Id) {
                                opp.OwnerId = techOwnerUser.Id;
                            }
                        }
                        else if (opp.OwnerId != oldOpp.OwnerId) 
                        {
                            User ownerUser = [SELECT Alias FROM User WHERE Id = :opp.OwnerId LIMIT 1];
                            if (ownerUser != null && opp.Tech_Owner__c != ownerUser.Alias && ownerUser.Name != 'API Epicor' ) 
                            {
                                opp.Tech_Owner__c = ownerUser.Alias;
                            }
                            else
                            {
                                opp.Tech_Owner__c = [SELECT Id FROM User WHERE Alias = 'NONE' LIMIT 1].Alias;
                            }
                        }

                    } 
                    catch (Exception e) {
                        System.debug('Error in OpportunityTrigger: ' + e.getMessage());
                    } finally {
                        isTriggerRunning = false;
                    }
                }   
            }
 
            if(trigger.isUpdate && trigger.isAfter)
            {
                for (Opportunity opp : Trigger.new) 
                {
                    if((opp.stageName == 'Lost' || opp.stageName == 'Cancel') && (trigger.oldMap.get(opp.Id).StageName != 'Lost' && trigger.oldMap.get(opp.Id).StageName != 'Cancel') )
                    {
                        AP005_EPICOR_CloseProject.closeProject(opp.Id,trigger.oldMap.get(opp.Id).StageName);
                    }
                }
            }
        }
}