public with sharing class ContactUpdateService {
    
    public static void updateContactFromChangeRequest(Change_Request__c changeRequest) {
        try {
            Contact student = [
                SELECT Id, FirstName, LastName, Email, Phone, MailingStreet,
                       MailingCity, MailingState, MailingPostalCode, MailingCountry
                FROM Contact 
                WHERE Id = :changeRequest.Student__c 
                WITH SECURITY_ENFORCED
                LIMIT 1
            ];
            
            // Mapear tipo de solicitação para campo do Contact
            Map<String, String> fieldMapping = getFieldMapping();
            String contactField = fieldMapping.get(changeRequest.Request_Type__c);
            
            if (contactField != null && Schema.sObjectType.Contact.fields.getMap().containsKey(contactField)) {
                student.put(contactField, changeRequest.New_Value__c);
                
                if (Schema.sObjectType.Contact.isUpdateable()) {
                    update student;
                }
            }
            
        } catch (Exception e) {
            throw new AuraHandledException('Erro ao atualizar contato: ' + e.getMessage());
        }
    }
    
    private static Map<String, String> getFieldMapping() {
        return new Map<String, String>{
            'Email Change' => 'Email',
            'Phone Change' => 'Phone',
            'Address Change' => 'MailingStreet',
            'Name Change' => 'FirstName', // Exemplo simplificado
            'Other' => 'Description'
        };
    }
}