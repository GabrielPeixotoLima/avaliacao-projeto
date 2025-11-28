public with sharing class ChangeRequestApprovalService {
    
    @AuraEnabled
    public static void processApproval(String changeRequestId, String action, String comments) {
        try {
            Change_Request__c cr = [
                SELECT Id, Status__c, Reviewer__c, Student__c, Contact_Field__c,
                       New_Value__c, Request_Type__c
                FROM Change_Request__c 
                WHERE Id = :changeRequestId 
                WITH SECURITY_ENFORCED
                LIMIT 1
            ];
            
            if (action == 'approve') {
                cr.Status__c = 'Approved';
                // Atualizar o Contact através do serviço dedicado
                ContactUpdateService.updateContactFromChangeRequest(cr);
            } else if (action == 'reject') {
                cr.Status__c = 'Rejected';
            }
            
            cr.Reviewer__c = UserInfo.getUserId();
            cr.Reviewed_Date__c = System.now();
            cr.Comments__c = comments;
            
            update cr;
            
            // Enviar notificação
            sendStatusNotification(cr);
            
        } catch (Exception e) {
            throw new AuraHandledException('Erro ao processar aprovação: ' + e.getMessage());
        }
    }
    
    @AuraEnabled(cacheable=true)
    public static List<Change_Request__c> getPendingChangeRequests() {
        try {
            return [
                SELECT Id, Name, Student__r.Name, Request_Type__c, 
                       New_Value__c, Old_Value__c, Reason__c, Created_Date__c
                FROM Change_Request__c 
                WHERE Status__c = 'Pending'
                ORDER BY CreatedDate ASC
                WITH SECURITY_ENFORCED
            ];
        } catch (Exception e) {
            throw new AuraHandledException('Erro ao buscar solicitações pendentes: ' + e.getMessage());
        }
    }
    
    private static void sendStatusNotification(Change_Request__c changeRequest) {
        // Implementar lógica de notificação via Platform Events ou Email
        // usando Flow para maior flexibilidade
    }
}