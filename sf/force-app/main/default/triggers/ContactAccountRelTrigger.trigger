trigger ContactAccountRelTrigger on AccountContactRelation (after insert) {

    AccountContactRelationshipHandler.updateRelationship(trigger.new);
}