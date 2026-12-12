# Reglas de R8 para la compilación release de Norday Habits.

# Glance crea cada ActionCallback por reflexión (Class.getDeclaredConstructor()),
# así que R8 no ve quién usa su constructor sin argumentos y lo borra. Sin esta
# regla, tocar una fila del widget 4×2 falla con
# «NoSuchMethodException: MarcarHabitoAction.<init> []» y no marca nada (12-dic).
-keep class * implements androidx.glance.appwidget.action.ActionCallback {
    <init>();
}
