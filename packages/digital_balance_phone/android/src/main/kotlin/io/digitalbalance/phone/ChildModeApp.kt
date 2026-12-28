package io.digitalbalance.phone

import android.content.Context
import android.content.pm.PackageManager
import android.os.Bundle
import java.io.File

/** Parola denemesinin sonucu. */
sealed interface PasswordCheck {
    data object Ok : PasswordCheck
    data class Wrong(val remaining: Int) : PasswordCheck
    data class Locked(val retryAfterSeconds: Long) : PasswordCheck
}

/**
 * Çocuk modunun uygulamadan istedikleri. Uygulama bunu parametresiz bir sınıfla uygular ve adını
 * manifestte `io.digitalbalance.phone.APP` meta verisiyle bildirir; böylece mod hangi süreçten
 * başlarsa başlasın (hizmet, etkinlik) bulunur.
 */
interface ChildModeApp {
    /** `child-mode.json` dosyasının klasörü. */
    fun dir(ctx: Context): File

    /** Bağlı erişilebilirlik hizmetindeki taraf; hizmet kapalıysa null. */
    val host: ChildModeHost?

    /** Erişilebilirlik hizmeti bağlı. */
    val connected: Boolean

    /** Kaynakları uygulamanın dilinde veren bağlam. */
    fun resources(ctx: Context): Context

    fun passwordSet(ctx: Context): Boolean
    fun setPassword(ctx: Context, password: String)

    /** Yanlış denemeleri sayar ve bekletir. */
    fun check(ctx: Context, password: String): PasswordCheck

    companion object {
        private const val KEY = "io.digitalbalance.phone.APP"

        internal fun find(ctx: Context): ChildModeApp {
            val meta: Bundle? = ctx.packageManager.getApplicationInfo(ctx.packageName, PackageManager.GET_META_DATA).metaData
            val name = checkNotNull(meta?.getString(KEY)) { "manifestte $KEY yok" }
            return Class.forName(name).getDeclaredConstructor().newInstance() as ChildModeApp
        }
    }
}

/** Uygulamanın dilindeki metin; `getString` telefonun dilini kullanırdı. */
internal fun Context.localized(id: Int, vararg args: Any): String =
    PhoneChildMode.app(this).resources(this).getString(id, *args)
