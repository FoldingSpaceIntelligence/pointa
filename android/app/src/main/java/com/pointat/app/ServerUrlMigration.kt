package com.pointat.app

internal data class ServerUrlResolution(
    val url: String,
    val persistUrl: Boolean,
    val clearSavedUrl: Boolean,
    val persistMigration: Boolean,
)

internal object ServerUrlMigration {
    fun resolve(
        saved: String?,
        defaultUrl: String,
        migrationDone: Boolean,
    ): ServerUrlResolution {
        val current = saved?.trim().orEmpty()
        val builtIn = defaultUrl.trim()

        if (builtIn.isEmpty()) {
            return ServerUrlResolution(
                url = current,
                persistUrl = false,
                clearSavedUrl = false,
                persistMigration = false,
            )
        }

        if (migrationDone) {
            return ServerUrlResolution(
                url = current.ifEmpty { builtIn },
                persistUrl = false,
                clearSavedUrl = false,
                persistMigration = false,
            )
        }

        val adoptBuiltIn = current.isEmpty() || current.startsWith("ws://")
        return ServerUrlResolution(
            url = if (adoptBuiltIn) builtIn else current,
            persistUrl = false,
            clearSavedUrl = adoptBuiltIn && current.isNotEmpty(),
            persistMigration = true,
        )
    }
}
