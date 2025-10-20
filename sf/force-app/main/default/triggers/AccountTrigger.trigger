trigger AccountTrigger on Account (before update) {
    // Define a static variable within the trigger to prevent recursion
    static Boolean isTriggerRunning = false;

    // Exit the trigger if it is already running to prevent infinite loop
    if (isTriggerRunning) {
        return;
    }

    // Set the static variable to true to prevent recursive calls
    isTriggerRunning = true;

    try {
        for (Account acc : Trigger.new) {
            Account oldAcc = Trigger.oldMap.get(acc.Id);

            System.debug('oldAcc ' + oldAcc);
            System.debug('oldAcc.Tech_Owner__c ' + oldAcc.Tech_Owner__c);
            System.debug('acc.Tech_Owner__c ' + acc.Tech_Owner__c);

            // Check if Tech_Owner__c was updated
            if (acc.Tech_Owner__c != oldAcc.Tech_Owner__c) {
                // Find the user with the matching alias
                List<User> techOwnerUserList = [SELECT Id FROM User WHERE Alias = :acc.Tech_Owner__c LIMIT 1];
                User techOwnerUser = techOwnerUserList.isEmpty() ? null : techOwnerUserList[0];
                System.debug('techOwnerUser ' + techOwnerUser);

                // If no user is found, get the default user with alias 'Godbout'
                if (techOwnerUser == null) {
                    techOwnerUser = [SELECT Id FROM User WHERE Alias = 'Godbout' LIMIT 1];
                    System.debug('Default techOwnerUser ' + techOwnerUser);
                }

                // Update OwnerId if a user is found and is different from the current owner
                if (techOwnerUser != null && acc.OwnerId != techOwnerUser.Id) {
                    acc.OwnerId = techOwnerUser.Id;
                }
            }
            // Check if OwnerId was updated
            else if (acc.OwnerId != oldAcc.OwnerId) {
                // Retrieve the new owner's alias
                User ownerUser = [SELECT Alias FROM User WHERE Id = :acc.OwnerId LIMIT 1];
                if (ownerUser != null && acc.Tech_Owner__c != ownerUser.Alias) {
                    acc.Tech_Owner__c = ownerUser.Alias;
                }
            }
        }

    } catch (Exception e) {
        // Handle exceptions if needed
        System.debug('Error in AccountTrigger: ' + e.getMessage());
    } finally {
        // Reset the static variable to allow future trigger executions
        isTriggerRunning = false;
    }
}