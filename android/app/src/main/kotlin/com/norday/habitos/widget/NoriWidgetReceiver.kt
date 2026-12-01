package com.norday.habitos.widget

import es.antonborri.home_widget.HomeWidgetGlanceWidgetReceiver

/**
 * El receptor del widget de Nori (T-009a). Android lo despierta con
 * APPWIDGET_UPDATE; el nombre completo con el que lo llama Dart está en
 * lib/services/widget_habits.dart.
 */
class NoriWidgetReceiver : HomeWidgetGlanceWidgetReceiver<NoriWidget>() {
    override val glanceAppWidget: NoriWidget = NoriWidget()
}
