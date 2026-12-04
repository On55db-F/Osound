package org.osound.osound

import okhttp3.OkHttpClient
import okhttp3.Request
import okhttp3.RequestBody.Companion.toRequestBody
import okhttp3.MediaType.Companion.toMediaTypeOrNull
import org.schabi.newpipe.extractor.downloader.Downloader
import org.schabi.newpipe.extractor.downloader.Request as ExtractorRequest
import org.schabi.newpipe.extractor.downloader.Response as ExtractorResponse
import java.util.concurrent.TimeUnit

class OkHttpDownloader(
    private val client: OkHttpClient = OkHttpClient.Builder()
        .connectTimeout(15, TimeUnit.SECONDS)
        .readTimeout(20, TimeUnit.SECONDS)
        .build()
) : Downloader() {

    override fun execute(request: ExtractorRequest): ExtractorResponse {
        val builder = Request.Builder().url(request.url())

        request.headers().forEach { (name, values) ->
            values.forEach { value ->
                builder.addHeader(name, value)
            }
        }

        if (builder.build().header("User-Agent") == null) {
            builder.header(
                "User-Agent",
                "Mozilla/5.0 (Windows NT 10.0; Win64; x64; rv:128.0) Gecko/20100101 Firefox/128.0"
            )
        }

        val body = request.dataToSend()?.let { bytes ->
            val contentType = builder.build().header("Content-Type")?.toMediaTypeOrNull()
            bytes.toRequestBody(contentType)
        }

        builder.method(request.httpMethod(), body)

        client.newCall(builder.build()).execute().use { response ->
            val responseBody = response.body?.string() ?: ""
            val headersMap = response.headers.toMultimap()
            return ExtractorResponse(
                response.code,
                response.message,
                headersMap,
                responseBody,
                response.request.url.toString()
            )
        }
    }
}
