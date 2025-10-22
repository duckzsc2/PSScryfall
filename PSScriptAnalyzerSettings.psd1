@{
    # Only diagnostic records of the specified severity will be generated.
    # Uncomment the following line if you only want Errors and Warnings in your script analysis.
    # Severity = @('Error','Warning')

    # Analyze **only** the following rules. Use IncludeRules when you want to run only a small subset of the default rules.
    # IncludeRules = @('PSAvoidDefaultValueForMandatoryParam', 'PSMissingModuleManifestField')

    # Do not analyze the following rules. Use ExcludeRules when you have inherited a codebase where you cannot (or do not want to) fix all violations.
    ExcludeRules = @('PSAvoidUsingPlainTextForPassword', 'PSAvoidUsingConvertToSecureStringWithPlainText')

    # You can use the following entry to supply parameters to rules that take parameters. For instance, the PSAvoidUsingCmdletAliases rule
    # takes a whitelist for aliases you want to allow.
    Rules = @{
        PSAvoidUsingCmdletAliases = @{
            Whitelist = @('cd', 'ls', 'cat', 'dir', 'echo', 'select', 'sort', 'ft', 'fl', 'fw')
        }
        PSProvideCommentHelp = @{
            Enable = $true
            ExportedOnly = $false
            BlockComment = $true
            VSCodeCorrection = $true
        }
    }
}
