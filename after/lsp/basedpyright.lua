return {
    settings = {
        basedpyright = {

            -- Import-Sortierung übernimmt Ruff
            disableOrganizeImports = true,

            analysis = {
                -- Typprüfung
                typeCheckingMode = "standard",

                -- Projektanalyse
                diagnosticMode = "openFilesOnly",
                autoSearchPaths = true,
                useLibraryCodeForTypes = true,

                -- Autovervollständigung
                autoImportCompletions = true,

                -- Inlay-Hints
                inlayHints = {
                    variableTypes = true,
                    callArgumentNames = true,
                    functionReturnTypes = true,
                },
            },
        },
    },
}
