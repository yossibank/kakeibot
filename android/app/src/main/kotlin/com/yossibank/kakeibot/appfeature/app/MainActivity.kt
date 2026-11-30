package com.yossibank.kakeibot.appfeature.app

import android.content.Intent
import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.activity.enableEdgeToEdge
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue

class MainActivity : ComponentActivity() {
    private var link: String? by mutableStateOf(null)

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)

        enableEdgeToEdge()

        link = if (savedInstanceState == null) {
            intent.getStringExtra(extraLink)
        } else {
            savedInstanceState.getString(extraLink)
        }

        setContent {
            RootView(
                link = link,
                onOpenLink = { link = null },
            )
        }
    }

    override fun onSaveInstanceState(outState: Bundle) {
        super.onSaveInstanceState(outState)

        outState.putString(extraLink, link)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)

        link = intent.getStringExtra(extraLink)
    }

    companion object {
        const val extraLink = "link"
    }
}
