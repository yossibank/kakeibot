package com.yossibank.kakeibot.featuremodels.shared.model

import com.yossibank.kakeibot.core.shared.Identifier
import kotlinx.serialization.KSerializer
import kotlinx.serialization.json.Json

internal object ModelSaved {
    private val json = Json { ignoreUnknownKeys = true }

    fun <Value> encode(
        serializer: KSerializer<Value>,
        value: Value,
    ): String = json.encodeToString(serializer, value)

    fun <Value> decode(
        serializer: KSerializer<Value>,
        text: String?,
    ): Value? {
        text ?: return null

        return try {
            json.decodeFromString(serializer, text)
        } catch (_: IllegalArgumentException) {
            null
        }
    }
}

internal val Identifier<*>?.savedText: String?
    get() = this?.toString()

internal fun <Owner> identifier(saved: String?): Identifier<Owner>? = saved?.let {
    Identifier.parse(it)
}
