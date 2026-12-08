/**
 * Sample service class that works alongside the Techzy class.
 * Demonstrates sharing, SOQL with bind variables, bulk-safe DML,
 * and basic error handling.
 */
public with sharing class TechzyAccountService {

    private final Techzy techzy;

    public TechzyAccountService() {
        this.techzy = new Techzy();
    }

    /**
     * Returns active Accounts whose name contains the search term.
     */
    public List<Account> searchAccounts(String searchTerm) {
        if (String.isBlank(searchTerm)) {
            return new List<Account>();
        }
        String likeTerm = '%' + String.escapeSingleQuotes(searchTerm.trim()) + '%';
        return [
            SELECT Id, Name, Industry, Phone
            FROM Account
            WHERE Name LIKE :likeTerm
            WITH USER_MODE
            ORDER BY Name
            LIMIT 50
        ];
    }

    /**
     * Creates Accounts in bulk from a list of names.
     * Returns the inserted records, or throws an AuraHandledException on failure.
     */
    public List<Account> createAccounts(List<String> accountNames) {
        List<Account> accountsToInsert = new List<Account>();

        for (String name : accountNames) {
            if (String.isNotBlank(name)) {
                accountsToInsert.add(new Account(Name = name.trim()));
            }
        }

        if (accountsToInsert.isEmpty()) {
            return accountsToInsert;
        }

        try {
            insert as user accountsToInsert;
        } catch (DmlException e) {
            System.debug(LoggingLevel.ERROR, 'Techzy account insert failed: ' + e.getMessage());
            throw new AuraHandledException('Could not create accounts: ' + e.getMessage());
        }

        return accountsToInsert;
    }

    /**
     * Updates the Industry field to 'Technology' for the given Account Ids.
     */
    public Integer markAsTechnology(Set<Id> accountIds) {
        if (accountIds == null || accountIds.isEmpty()) {
            return 0;
        }

        List<Account> accounts = [
            SELECT Id, Industry
            FROM Account
            WHERE Id IN :accountIds
            WITH USER_MODE
        ];

        for (Account acc : accounts) {
            acc.Industry = 'Technology';
        }

        update as user accounts;
        return accounts.size();
    }
}
//sample apex class created by mfzzz.