package com.enginex.darkzero

import android.app.Service
import android.content.Intent
import android.os.IBinder
import kotlinx.coroutines.*
import org.msgpack.core.MessagePack
import org.msgpack.core.MessagePacker
import org.msgpack.core.MessageUnpacker
import java.io.*
import java.net.*
import java.util.concurrent.*

class BridgeService : Service() {
    
    private val serviceScope = CoroutineScope(Dispatchers.IO + SupervisorJob())
    private lateinit var socketClient: Socket
    private lateinit var pythonProcess: Process
    private val messageQueue = ConcurrentLinkedQueue<ByteArray>()
    private val responseHandlers = ConcurrentHashMap<String, (ByteArray) -> Unit>()
    
    companion object {
        private const val PYTHON_SERVER_PORT = 8765
        private const val LOCAL_HOST = "127.0.0.1"
        private const val RECONNECT_DELAY = 1000L
    }
    
    override fun onCreate() {
        super.onCreate()
        startPythonEngine()
        establishSocketConnection()
    }
    
    override fun onBind(intent: Intent?): IBinder? = null
    
    private fun startPythonEngine() {
        serviceScope.launch {
            try {
                // Start Python engine as subprocess
                val pythonPath = File(applicationContext.filesDir, "python_engine/main.py")
                pythonProcess = ProcessBuilder()
                    .command("python", pythonPath.absolutePath)
                    .directory(File(applicationContext.filesDir, "python_engine"))
                    .start()
                
                // Wait for Python server to start
                delay(2000)
                
            } catch (e: Exception) {
                logError("Failed to start Python engine: ${e.message}")
            }
        }
    }
    
    private fun establishSocketConnection() {
        serviceScope.launch {
            while (true) {
                try {
                    socketClient = Socket(LOCAL_HOST, PYTHON_SERVER_PORT)
                    logInfo("Connected to Python engine")
                    
                    // Start message listener
                    startMessageListener()
                    break
                    
                } catch (e: ConnectException) {
                    logError("Connection failed, retrying in ${RECONNECT_DELAY}ms")
                    delay(RECONNECT_DELAY)
                } catch (e: Exception) {
                    logError("Socket connection error: ${e.message}")
                    delay(RECONNECT_DELAY)
                }
            }
        }
    }
    
    private fun startMessageListener() {
        serviceScope.launch {
            try {
                val inputStream = socketClient.getInputStream()
                val unpacker = MessagePack.newDefaultUnpacker(inputStream)
                
                while (socketClient.isConnected) {
                    if (unpacker.hasNext()) {
                        val message = unpacker.unpackValue()
                        processMessage(message)
                    }
                }
            } catch (e: Exception) {
                logError("Message listener error: ${e.message}")
                // Attempt reconnection
                establishSocketConnection()
            }
        }
    }
    
    suspend fun sendMessageToPython(data: Map<String, Any>): ByteArray? = withContext(Dispatchers.IO) {
        return@withContext try {
            val outputStream = socketClient.getOutputStream()
            val packer = MessagePack.newDefaultPacker(outputStream)
            
            // Pack the message
            packer.packMapHeader(data.size)
            data.forEach { (key, value) ->
                packer.packString(key)
                when (value) {
                    is String -> packer.packString(value)
                    is Int -> packer.packInt(value)
                    is Double -> packer.packDouble(value)
                    is Boolean -> packer.packBoolean(value)
                    else -> packer.packString(value.toString())
                }
            }
            packer.flush()
            
            // Wait for response (simplified - in production, use proper async handling)
            val response = receiveResponse()
            response
            
        } catch (e: Exception) {
            logError("Send message error: ${e.message}")
            null
        }
    }
    
    private suspend fun receiveResponse(): ByteArray = withContext(Dispatchers.IO) {
        val inputStream = socketClient.getInputStream()
        val buffer = ByteArray(4096)
        val bytesRead = inputStream.read(buffer)
        buffer.copyOf(bytesRead)
    }
    
    private fun processMessage(message: Any) {
        // Handle incoming messages from Python
        when (message) {
            is Map<*, *> -> {
                val messageId = message["id"] as? String
                val response = message["data"]
                
                messageId?.let { id ->
                    responseHandlers[id]?.invoke(message.toString().toByteArray())
                    responseHandlers.remove(id)
                }
            }
        }
    }
    
    private fun logError(message: String) {
        android.util.Log.e("BridgeService", message)
    }
    
    private fun logInfo(message: String) {
        android.util.Log.i("BridgeService", message)
    }
    
    override fun onDestroy() {
        super.onDestroy()
        serviceScope.cancel()
        
        try {
            socketClient.close()
            pythonProcess.destroy()
        } catch (e: Exception) {
            logError("Cleanup error: ${e.message}")
        }
    }
}
