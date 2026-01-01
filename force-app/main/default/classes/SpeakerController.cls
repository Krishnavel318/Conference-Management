public with sharing class SpeakerController {

    @AuraEnabled(cacheable=true)
    public static List<Speaker__c> searchSpeakers(String name, String speciality) {
        String soql =
            'SELECT Id, Name, Email__c, Bio__c, Speciality__c ' +
            'FROM Speaker__c WHERE Id != null';

        if (String.isNotBlank(name)) {
            soql += ' AND Name LIKE \'%' + String.escapeSingleQuotes(name) + '%\'';
        }

        if (String.isNotBlank(speciality)) {
            soql += ' AND Speciality__c = \'' + speciality + '\'';
        }

        return Database.query(soql);
    }

    @AuraEnabled(cacheable=true)
    public static List<Session__c> getSessionsByDate(Date sessionDate) {
        return [
            SELECT Id, Name, Start_Time__c, End_Time__c
            FROM Session__c
            WHERE Session_Date__c = :sessionDate
        ];
    }

    @AuraEnabled(cacheable=true)
    public static Boolean isSpeakerAvailable(Id speakerId, Date sessionDate) {
        Integer cnt = [
            SELECT COUNT()
            FROM Speaker_Assignment__c
            WHERE Speaker__c = :speakerId
            AND Session__r.Session_Date__c = :sessionDate
        ];
        return cnt == 0;
    }

    @AuraEnabled
    public static void createAssignment(Id speakerId, Id sessionId) {
        
        // 1. Get Session Name
    Session__c session = [
        SELECT Name
        FROM Session__c
        WHERE Id = :sessionId
        LIMIT 1
    ];
        
        insert new Speaker_Assignment__c(
            Name = session.Name + ' Assignment',
            Speaker__c = speakerId,
            Session__c = sessionId
        );
    }
}