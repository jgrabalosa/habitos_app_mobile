package com.norday.habitos.widget

import android.content.Context
import android.net.Uri
import androidx.glance.GlanceId
import androidx.glance.action.ActionParameters
import androidx.glance.appwidget.action.ActionCallback
import es.antonborri.home_widget.HomeWidgetBackgroundIntent

/** El parámetro de [MarcarHabitoAction]: el id del hábito que se toca. */
val CLAVE_ID_HABITO = ActionParameters.Key<Long>("habito_id")

/**
 * Un toque en una fila `tocable` del 4×2 (T-249). Solo avisa a Dart, por el
 * receptor de segundo plano de `home_widget`, con `nordayhabitos://marcar?id=<id>`;
 * **no marca nada** aquí y no llama al backend: quien marca es el callback de Dart
 * (T-250).
 */
class MarcarHabitoAction : ActionCallback {
    override suspend fun onAction(
        context: Context,
        glanceId: GlanceId,
        parameters: ActionParameters,
    ) {
        val id = parameters[CLAVE_ID_HABITO] ?: return
        HomeWidgetBackgroundIntent.getBroadcast(
            context,
            Uri.parse("nordayhabitos://marcar?id=$id"),
        ).send()
    }
}
