package io.digitalbalance.phone

import android.app.Activity
import android.content.Context
import android.content.Intent
import android.hardware.biometrics.BiometricManager
import android.hardware.biometrics.BiometricPrompt
import android.os.Build
import android.os.Bundle
import android.os.CancellationSignal
import android.os.SystemClock

/**
 * Çocuk modundan parmak iziyle çıkış. Telefonun ekran kilidi kabul edilmez: ortak telefonda çocuk
 * onu biliyor olabilir. Onay penceresi kapatan ekranın altında kalacağı için o bu sırada kalkar.
 */
class ExitActivity : Activity() {
    private val cancel = CancellationSignal()

    override fun onCreate(state: Bundle?) {
        super.onCreate(state)
        if (!PhoneChildMode.mode(this).active || !available(this)) return finish()
        val prompt = BiometricPrompt.Builder(this).setTitle(localized(R.string.child_exit_title))
            .setNegativeButton(localized(R.string.child_back), mainExecutor) { _, _ -> finish() }
        if (Build.VERSION.SDK_INT >= 30) prompt.setAllowedAuthenticators(BiometricManager.Authenticators.BIOMETRIC_STRONG)
        prompt.build().authenticate(cancel, mainExecutor, object : BiometricPrompt.AuthenticationCallback() {
            override fun onAuthenticationSucceeded(r: BiometricPrompt.AuthenticationResult) {
                PhoneChildMode.mode(this@ExitActivity).stop()
                PhoneChildMode.app(this@ExitActivity).host?.refresh()
                finish()
            }

            override fun onAuthenticationError(code: Int, message: CharSequence?) = finish()
        })
    }

    override fun onResume() {
        super.onResume()
        PhoneChildMode.exitShown = true
        PhoneChildMode.app(this).host?.refresh()
    }

    /** Başka bir pencere öne geçti: ayrıcalık hemen biter. */
    override fun onStop() {
        PhoneChildMode.exitShown = false
        PhoneChildMode.exitAsked = 0
        PhoneChildMode.app(this).host?.refresh()
        cancel.cancel()
        super.onStop()
        if (!isFinishing) finish()
    }

    companion object {
        fun available(ctx: Context): Boolean {
            val m = ctx.getSystemService(BiometricManager::class.java) ?: return false
            return if (Build.VERSION.SDK_INT >= 30) {
                m.canAuthenticate(BiometricManager.Authenticators.BIOMETRIC_STRONG) == BiometricManager.BIOMETRIC_SUCCESS
            } else {
                @Suppress("DEPRECATION")
                m.canAuthenticate() == BiometricManager.BIOMETRIC_SUCCESS
            }
        }

        fun open(ctx: Context) {
            PhoneChildMode.exitAsked = SystemClock.elapsedRealtime()
            ctx.startActivity(Intent(ctx, ExitActivity::class.java).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_NO_ANIMATION))
        }
    }
}
