package com.pointa.app

data class LearnerPrerequisiteState(
    val overlayGranted: Boolean,
    val runtimePermissionsRequested: Boolean,
    val missingRuntimePermissions: Boolean,
)

enum class LearnerStartStep {
    RequestOverlayPermission,
    RequestRuntimePermissions,
    RequestRuntimePermissionSettings,
    RequestScreenCapture,
}

object LearnerStartPolicy {
    fun next(state: LearnerPrerequisiteState): LearnerStartStep = when {
        state.missingRuntimePermissions && !state.runtimePermissionsRequested ->
            LearnerStartStep.RequestRuntimePermissions
        state.missingRuntimePermissions ->
            LearnerStartStep.RequestRuntimePermissionSettings
        !state.overlayGranted -> LearnerStartStep.RequestOverlayPermission
        else -> LearnerStartStep.RequestScreenCapture
    }
}
