@isTest
private class ChangeRequestControllerTest {
    
    @TestSetup
    static void setupTestData() {
        // Criar dados de teste
        Contact student = new Contact(
            FirstName = 'Test',
            LastName = 'Student',
            Email = 'test.student@example.com'
        );
        insert student;
        
        Change_Request__c changeRequest = new Change_Request__c(
            Student__c = student.Id,
            Request_Type__c = 'Email Change',
            New_Value__c = 'new.email@example.com',
            Old_Value__c = 'old.email@example.com',
            Reason__c = 'Test reason',
            Status__c = 'Pending'
        );
        insert changeRequest;
    }
    
    @isTest
    static void testGetStudentChangeRequests() {
        Contact student = [SELECT Id FROM Contact LIMIT 1];
        
        Test.startTest();
        List<Change_Request__c> requests = ChangeRequestController.getStudentChangeRequests(student.Id);
        Test.stopTest();
        
        System.assertEquals(1, requests.size(), 'Deve retornar uma solicitação');
    }
    
    @isTest
    static void testCreateChangeRequest() {
        Contact student = [SELECT Id FROM Contact LIMIT 1];
        Change_Request__c newRequest = new Change_Request__c(
            Student__c = student.Id,
            Request_Type__c = 'Phone Change',
            New_Value__c = '123456789',
            Old_Value__c = '987654321',
            Reason__c = 'Test creation'
        );
        
        Test.startTest();
        String requestId = ChangeRequestController.createChangeRequest(newRequest);
        Test.stopTest();
        
        System.assertNotEquals(null, requestId, 'Deve retornar o ID da solicitação criada');
    }
    
    @isTest
    static void testGetChangeRequestDetail() {
        Change_Request__c cr = [SELECT Id FROM Change_Request__c LIMIT 1];
        
        Test.startTest();
        Change_Request__c detail = ChangeRequestController.getChangeRequestDetail(cr.Id);
        Test.stopTest();
        
        System.assertNotEquals(null, detail, 'Deve retornar os detalhes da solicitação');
    }
}