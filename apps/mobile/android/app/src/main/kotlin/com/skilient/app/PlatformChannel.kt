package com.skilient.app

import android.app.Activity
import android.util.Log
import androidx.credentials.Credential
import androidx.credentials.CredentialManager
import androidx.credentials.CredentialManagerCallback
import androidx.credentials.CustomCredential
import androidx.credentials.GetCredentialRequest
import androidx.credentials.GetCredentialResponse
import androidx.credentials.exceptions.GetCredentialCancellationException
import androidx.credentials.exceptions.GetCredentialException
import com.google.android.libraries.identity.googleid.GetSignInWithGoogleOption
import com.google.android.libraries.identity.googleid.GoogleIdTokenCredential
import com.google.android.libraries.identity.googleid.GoogleIdTokenParsingException
import com.google.android.play.core.integrity.IntegrityManagerFactory
import com.google.android.play.core.integrity.StandardIntegrityException
import com.google.android.play.core.integrity.StandardIntegrityManager.PrepareIntegrityTokenRequest
import com.google.android.play.core.integrity.StandardIntegrityManager.StandardIntegrityTokenProvider
import com.google.android.play.core.integrity.StandardIntegrityManager.StandardIntegrityTokenRequest
import com.google.android.play.core.integrity.model.StandardIntegrityErrorCode
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * The app's native channel (the table at the end of docs/mobile/gateway.md): Google's ID token and Play Integrity.
 * Tokens go to Dart only. Nothing here writes one, or a nonce or hash, to the log.
 */
class PlatformChannel(private val activity: Activity) : MethodChannel.MethodCallHandler {
    /** Preparing one takes seconds and Play allows five a minute, so it is kept and used again. */
    private var integrityProvider: Pair<Long, StandardIntegrityTokenProvider>? = null

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "googleIdToken" -> {
                val serverClientId = call.argument<String>("serverClientId")
                val nonce = call.argument<String>("nonce")
                if (serverClientId.isNullOrEmpty() || nonce.isNullOrEmpty()) return result.invalid(call.method)
                googleIdToken(serverClientId, nonce, result)
            }
            "integrityToken" -> {
                val project = call.argument<String>("cloudProjectNumber")?.toLongOrNull()
                val requestHash = call.argument<String>("requestHash")
                if (project == null || requestHash.isNullOrEmpty()) return result.invalid(call.method)
                integrityToken(project, requestHash, result)
            }
            else -> result.notImplemented()
        }
    }

    private fun googleIdToken(serverClientId: String, nonce: String, result: MethodChannel.Result) {
        val option = GetSignInWithGoogleOption.Builder(serverClientId).setNonce(nonce).build()
        CredentialManager.create(activity).getCredentialAsync(
            activity,
            GetCredentialRequest.Builder().addCredentialOption(option).build(),
            null,
            { activity.runOnUiThread(it) },
            object : CredentialManagerCallback<GetCredentialResponse, GetCredentialException> {
                override fun onResult(response: GetCredentialResponse) {
                    val token = idToken(response.credential)
                    if (token == null) result.unavailable("google", "unexpected credential") else result.success(token)
                }

                override fun onError(e: GetCredentialException) {
                    if (e !is GetCredentialCancellationException) return result.unavailable("google", "${e.type}: ${e.errorMessage}")
                    // Google also answers "cancelled" when this build's signing key isn't registered with it
                    // (docs/mobile/README.md, "When something doesn't work"), so the reason is worth a line.
                    Log.w(TAG, "google: closed: ${e.errorMessage}")
                    result.success(null)
                }
            },
        )
    }

    private fun idToken(credential: Credential): String? {
        if (credential !is CustomCredential || credential.type !in GOOGLE_TYPES) return null
        return try {
            GoogleIdTokenCredential.createFrom(credential.data).idToken
        } catch (_: GoogleIdTokenParsingException) {
            null
        }
    }

    private fun integrityToken(project: Long, requestHash: String, result: MethodChannel.Result) {
        val held = integrityProvider?.takeIf { it.first == project }?.second
        if (held == null) return prepareIntegrity(project, requestHash, result)
        held.request(tokenRequest(requestHash))
            .addOnSuccessListener { result.success(it.token()) }
            .addOnFailureListener { e ->
                // A provider held for long expires; a new one is asked for once.
                if (e is StandardIntegrityException && e.errorCode == StandardIntegrityErrorCode.INTEGRITY_TOKEN_PROVIDER_INVALID) {
                    prepareIntegrity(project, requestHash, result)
                } else {
                    result.unavailable("integrity", integrityReason(e))
                }
            }
    }

    private fun prepareIntegrity(project: Long, requestHash: String, result: MethodChannel.Result) {
        integrityProvider = null
        IntegrityManagerFactory.createStandard(activity.applicationContext)
            .prepareIntegrityToken(PrepareIntegrityTokenRequest.builder().setCloudProjectNumber(project).build())
            .onSuccessTask { provider ->
                integrityProvider = project to provider
                provider.request(tokenRequest(requestHash))
            }
            .addOnSuccessListener { result.success(it.token()) }
            .addOnFailureListener { result.unavailable("integrity", integrityReason(it)) }
    }

    private fun tokenRequest(requestHash: String) = StandardIntegrityTokenRequest.builder().setRequestHash(requestHash).build()

    private fun integrityReason(e: Exception) = if (e is StandardIntegrityException) "code ${e.errorCode}" else e.javaClass.simpleName

    private fun MethodChannel.Result.invalid(method: String) = error("invalid_arguments", "$method: missing or malformed arguments", null)

    private fun MethodChannel.Result.unavailable(what: String, reason: String) {
        Log.w(TAG, "$what: unavailable: $reason")
        error("unavailable", reason, null)
    }

    companion object {
        const val NAME = "com.skilient.app/platform"
        private const val TAG = "Skilient"
        private val GOOGLE_TYPES = setOf(
            GoogleIdTokenCredential.TYPE_GOOGLE_ID_TOKEN_CREDENTIAL,
            GoogleIdTokenCredential.TYPE_GOOGLE_ID_TOKEN_SIWG_CREDENTIAL,
        )
    }
}
