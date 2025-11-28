public with sharing class ChangeRequestController {
    
    @AuraEnabled(cacheable=true)
    public static List<Change_Request__c> getStudentChangeRequests(String studentId) {
        try {
            return [
                SELECT Id, Name, Request_Type__c, New_Value__c, Old_Value__c, 
                       Status__c, Reason__c, Created_Date__c, Reviewer__r.Name,
                       Reviewed_Date__c, Comments__c
                FROM Change_Request__c 
                WHERE Student__c = :studentId 
                ORDER BY CreatedDate DESC
                WITH SECURITY_ENFORCED
            ];
        } catch (Exception e) {
            throw new AuraHandledException('Erro ao buscar solicitações: ' + e.getMessage());
        }
    }
    
    @AuraEnabled
    public static String createChangeRequest(Change_Request__c changeRequest) {
        try {
            changeRequest.Status__c = 'Pending';
            changeRequest.Created_Date__c = System.now();
            
            // Validar permissões do usuário
            if (!Schema.sObjectType.Change_Request__c.isCreateable()) {
                throw new AuraHandledException('Sem permissão para criar solicitação');
            }
            
            insert changeRequest;
            return changeRequest.Id;
        } catch (Exception e) {
            throw new AuraHandledException('Erro ao criar solicitação: ' + e.getMessage());
        }
    }
    
    @AuraEnabled(cacheable=true)
    public static Change_Request__c getChangeRequestDetail(String recordId) {
        try {
            return [
                SELECT Id, Name, Student__c, Student__r.Name, Request_Type__c, 
                       New_Value__c, Old_Value__c, Status__c, Reason__c,
                       Reviewer__r.Name, Reviewed_Date__c, Comments__c,
                       Contact_Field__c
                FROM Change_Request__c 
                WHERE Id = :recordId 
                WITH SECURITY_ENFORCED
                LIMIT 1
            ];
        } catch (Exception e) {
            throw new AuraHandledException('Erro ao buscar detalhes: ' + e.getMessage());
        }
    }
}