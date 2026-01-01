@isTest
public class SpeakerAssignmentHandlerTest {

    @testSetup
    static void setupData() {

        // Speaker
        Speaker__c speaker = new Speaker__c(
            Name = 'John Speaker',
            Email__c = 'john@test.com',
            Speciality__c = 'Apex'
        );
        insert speaker;

        // Session 1
        Session__c session1 = new Session__c(
            Name = 'Apex Basics',
            Session_Date__c = Date.today().addDays(2),
            Start_Time__c = Time.newInstance(10, 0, 0, 0),
            End_Time__c = Time.newInstance(11, 0, 0, 0),
            Level__c = 'Beginner'
        );

        // Session 2 (OVERLAPS with session1)
        Session__c session2 = new Session__c(
            Name = 'Advanced Apex',
            Session_Date__c = session1.Session_Date__c,
            Start_Time__c = Time.newInstance(10, 30, 0, 0),
            End_Time__c = Time.newInstance(11, 30, 0, 0),
            Level__c = 'Advanced'
        );

        insert new List<Session__c>{ session1, session2 };

        // Existing assignment
        insert new Speaker_Assignment__c(
            Speaker__c = speaker.Id,
            Session__c = session1.Id
        );
    }

    @isTest
    static void testOverlappingSessionBlocked() {

        Speaker__c speaker = [SELECT Id FROM Speaker__c LIMIT 1];
        Session__c overlappingSession = [
            SELECT Id FROM Session__c WHERE Name = 'Advanced Apex'
        ];

        Speaker_Assignment__c sa = new Speaker_Assignment__c(
            Speaker__c = speaker.Id,
            Session__c = overlappingSession.Id
        );

        Test.startTest();
        try {
            insert sa;
            System.assert(false, 'Expected overlap error');
        } catch (DmlException e) {
            System.assert(
                e.getMessage().contains('Speaker is already booked for this time'),
                'Correct overlap error thrown'
            );
        }
        Test.stopTest();
    }
}