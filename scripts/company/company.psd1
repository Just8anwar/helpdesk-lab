@{
    # Short name = the name used for the group, the shared folder and the sign-in script.
    Departments = @(
        @{ Name = 'Management'; Title = 'Management' }
        @{ Name = 'HR'; Title = 'Human Resources' }
        @{ Name = 'Finance'; Title = 'Finance' }
        @{ Name = 'Marketing'; Title = 'Marketing' }
        @{ Name = 'PlayerSupport'; Title = 'Player Support' }
        @{ Name = 'Development'; Title = 'Development' }
        @{ Name = 'IT'; Title = 'Information Technology' }
    )

    # The names of the machines and services that DNS must know.
    DnsRecords = @(
        @{ Name = 'lm-srv01'; Address = '10.20.30.20' }
        @{ Name = 'intranet'; Address = '10.20.30.20' }
        @{ Name = 'tickets'; Address = '10.20.30.20' }
        @{ Name = 'play'; Address = '10.20.30.20' }
        @{ Name = 'timesheets'; Address = '10.99.0.1' }
    )
}
