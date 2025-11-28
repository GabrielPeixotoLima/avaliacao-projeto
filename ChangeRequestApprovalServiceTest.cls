@isTest
private class ChangeRequestApprovalServiceTest {
    
    @TestSetup
    static void setupTestData() {
        Contact student = new Contact(
            FirstName = 'Test',
            LastName = 'Student',
            Email = 'test@example.com',
            Phone = '123456789'
        );
        insert student;
        
        Change_Request__c changeRequest = new Change_Request__c(
            Student__c = student.Id,
            Request_Type__c = 'Email Change',
            New_Value__c = 'new.email@example.com',
            Old_Value__c = 'test@example.com',
            Reason__c = 'Test reason',
            Status__c = 'Pending'
        );
        insert changeRequest;
    }
    
    @isTest
    static void testProcessApprovalApprove() {
        Change_Request__c cr = [SELECT Id FROM Change_Request__c LIMIT 1];
        
        Test.startTest();
        ChangeRequestApprovalService.processApproval(cr.Id, 'approve', 'Test approval');
        Test.stopTest();
        
        Change_Request__c updatedCr = [SELECT Status__c FROM Change_Request__c WHERE Id = :cr.Id];
        System.assertEquals('Approved', updatedCr.Status__c, 'Status deve ser Aprovado');
    }
    
    @isTest
    static void testProcessApprovalReject() {
        Change_Request__c cr = [SELECT Id FROM Change_Request__c LIMIT 1];
        
        Test.startTest();
        ChangeRequestApprovalService.processApproval(cr.Id, 'reject', 'Test rejection');
        Test.stopTest();
        
        Change_Request__c updatedCr = [SELECT Status__c FROM Change_Request__c WHERE Id = :cr.Id];
        System.assertEquals('Rejected', updatedCr.Status__c, 'Status deve ser Rejeitado');
    }
    
    @isTest
    static void testGetPendingChangeRequests() {
        Test.startTest();
        List<Change_Request__c> requests = ChangeRequestApprovalService.getPendingChangeRequests();
        Test.stopTest();
        
        System.assertEquals(1, requests.size(), 'Deve retornar solicitações pendentes');
    }
}