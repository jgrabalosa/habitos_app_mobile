package com.norday.habitos.widget

import es.antonborri.home_widget.HomeWidgetGlanceWidgetReceiver

/**
 * El receptor del widget de Nori 2×2 («Nori», T-009a). Android lo despierta con
 * APPWIDGET_UPDATE; el nombre completo con el que lo llama Dart está en
 * lib/services/widget_habits.dart. **No se cambia el nombre de la clase**: los
 * widgets que ya hay puestos en el escritorio dependen de él.
 */
class NoriWidgetReceiver : HomeWidgetGlanceWidgetReceiver<NoriWidget>() {
    override val glanceAppWidget: NoriWidget = NoriWidget(Diseno.DOS_DOS)
}

/** El receptor del 2×1 («Nori pequeño», T-166). */
class NoriWidgetPequenoReceiver : HomeWidgetGlanceWidgetReceiver<NoriWidget>() {
    override val glanceAppWidget: NoriWidget = NoriWidget(Diseno.DOS_UNO)
}

/** El receptor del 4×2 («Nori y tus hábitos», T-166). */
class NoriWidgetAnchoReceiver : HomeWidgetGlanceWidgetReceiver<NoriWidget>() {
    override val glanceAppWidget: NoriWidget = NoriWidget(Diseno.CUATRO_DOS)
}
