@isTest
public class SpeakerControllerTest {

    @testSetup
    static void setupData() {

        // Speaker
        Speaker__c speaker = new Speaker__c(
            Name = 'Alice Speaker',
            Email__c = 'alice@test.com',
            Bio__c = 'Salesforce expert',
            Speciality__c = 'LWC'
        );
        insert speaker;

        // Session
        Session__c session = new Session__c(
            Name = 'LWC Deep Dive',
            Session_Date__c = Date.today().addDays(5),
            Start_Time__c = Time.newInstance(14, 0, 0, 0),
            End_Time__c = Time.newInstance(15, 0, 0, 0),
            Level__c = 'Advanced'
        );
        insert session;
    }

    // -----------------------------
    // Test: Search Speakers
    // -----------------------------
    @isTest
    static void testSearchSpeakers() {

        Test.startTest();
        List<Speaker__c> results =
            SpeakerController.searchSpeakers('Alice', 'LWC');
        Test.stopTest();

        System.assertEquals(1, results.size());
        System.assertEquals('Alice Speaker', results[0].Name);
    }

    // -----------------------------
    // Test: Speaker Availability
    // -----------------------------
    @isTest
    static void testSpeakerAvailability() {

        Speaker__c speaker = [SELECT Id FROM Speaker__c LIMIT 1];
        Date sessionDate = Date.today().addDays(5);

        Test.startTest();
        Boolean available =
            SpeakerController.isSpeakerAvailable(speaker.Id, sessionDate);
        Test.stopTest();

        System.assertEquals(true, available);
    }

    // -----------------------------
    // Test: Get Sessions by Date
    // -----------------------------
    @isTest
    static void testGetSessionsByDate() {

        Date sessionDate = Date.today().addDays(5);

        Test.startTest();
        List<Session__c> sessions =
            SpeakerController.getSessionsByDate(sessionDate);
        Test.stopTest();

        System.assertEquals(1, sessions.size());
        System.assertEquals('LWC Deep Dive', sessions[0].Name);
    }

    // -----------------------------
    // Test: Create Assignment
    // -----------------------------
    @isTest
    static void testCreateAssignment() {

        Speaker__c speaker = [SELECT Id FROM Speaker__c LIMIT 1];
        Session__c session = [SELECT Id, Name FROM Session__c LIMIT 1];

        Test.startTest();
        SpeakerController.createAssignment(speaker.Id, session.Id);
        Test.stopTest();

        Speaker_Assignment__c sa = [
            SELECT Name, Speaker__c, Session__c
            FROM Speaker_Assignment__c
            LIMIT 1
        ];

        System.assertEquals(
            session.Name + ' Assignment',
            sa.Name,
            'Assignment name should be session name + Assignment'
        );
        System.assertEquals(speaker.Id, sa.Speaker__c);
        System.assertEquals(session.Id, sa.Session__c);
    }
}