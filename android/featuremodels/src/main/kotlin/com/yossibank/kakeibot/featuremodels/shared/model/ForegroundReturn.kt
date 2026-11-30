package com.yossibank.kakeibot.featuremodels.shared.model

class ForegroundReturn {
    private var wasBackground = false

    enum class Phase {
        active,
        inactive,
        background,
    }

    fun receive(phase: Phase): Boolean = when (phase) {
        Phase.background -> {
            wasBackground = true

            false
        }

        Phase.active -> {
            val isReturn = wasBackground
            wasBackground = false

            isReturn
        }

        Phase.inactive -> {
            false
        }
    }
}
