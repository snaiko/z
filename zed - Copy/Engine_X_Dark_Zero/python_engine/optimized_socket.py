#!/usr/bin/env python3
"""
Optimized Socket Server for <10ms latency
High-performance communication layer for Engine X
"""

import asyncio
import socket
import time
import msgpack
from typing import Dict, Any, Optional
import logging

logger = logging.getLogger(__name__)

class OptimizedSocketServer:
    """Ultra-low latency socket server"""
    
    def __init__(self, host='127.0.0.1', port=8765):
        self.host = host
        self.port = port
        self.server = None
        self.client_handlers = {}
        
        # Performance optimizations
        self._socket_buffer_size = 64 * 1024  # 64KB buffer
        self._tcp_nodelay = True  # Disable Nagle's algorithm
        self._keepalive = True
        
        # Latency tracking
        self.latency_samples = []
        self.max_samples = 1000
        
    async def start(self):
        """Start optimized socket server"""
        # Create server with optimized settings
        self.server = await asyncio.start_server(
            self.handle_client_optimized,
            self.host,
            self.port,
            reuse_address=True,
            reuse_port=True,
        )
        
        logger.info(f"Optimized socket server started on {self.host}:{self.port}")
        
        async with self.server:
            await self.server.serve_forever()
    
    async def handle_client_optimized(self, 
                                    reader: asyncio.StreamReader, 
                                    writer: asyncio.StreamWriter):
        """Optimized client handler for minimal latency"""
        client_id = f"{writer.get_extra_info('peername')}"
        
        # Optimize socket settings
        sock = writer.get_extra_info('socket')
        if sock:
            sock.setsockopt(socket.IPPROTO_TCP, socket.TCP_NODELAY, 1)
            sock.setsockopt(socket.SOL_SOCKET, socket.SO_KEEPALIVE, 1)
            sock.setsockopt(socket.SOL_SOCKET, socket.SO_SNDBUF, self._socket_buffer_size)
            sock.setsockopt(socket.SOL_SOCKET, socket.SO_RCVBUF, self._socket_buffer_size)
        
        # Use pre-allocated unpacker for better performance
        unpacker = msgpack.Unpacker(raw=False, use_list=False, strict_map_key=False)
        
        try:
            while True:
                # Read data in larger chunks for better throughput
                data = await reader.read(self._socket_buffer_size)
                if not data:
                    break
                
                # Track latency
                start_time = time.perf_counter()
                
                unpacker.feed(data)
                
                for unpacked in unpacker:
                    # Process message immediately for minimal latency
                    response = await self.process_message_optimized(unpacked, client_id)
                    
                    # Send response immediately
                    packed_response = msgpack.packb(response, use_bin_type=True)
                    writer.write(packed_response)
                    await writer.drain()
                    
                    # Track latency
                    end_time = time.perf_counter()
                    latency = (end_time - start_time) * 1000  # Convert to ms
                    self.track_latency(latency)
                    
        except asyncio.CancelledError:
            pass
        except Exception as e:
            logger.error(f"Optimized client handler error: {e}")
        finally:
            writer.close()
            await writer.wait_closed()
    
    async def process_message_optimized(self, 
                                      message: Dict[str, Any], 
                                      client_id: str) -> Dict[str, Any]:
        """Optimized message processing for minimal latency"""
        try:
            # Fast path for common commands
            command = message.get('command', '')
            message_id = message.get('id', f"{client_id}_{int(time.time() * 1000000)}")
            
            # Pre-built responses for common commands
            if command == 'ping':
                return {
                    'id': message_id,
                    'status': 'success',
                    'result': {'pong': True},
                    'timestamp': time.time()
                }
            
            elif command == 'health_check':
                return {
                    'id': message_id,
                    'status': 'success',
                    'result': {
                        'status': 'healthy',
                        'avg_latency': self.get_average_latency(),
                        'uptime': time.time()
                    },
                    'timestamp': time.time()
                }
            
            # For other commands, delegate to main processor
            # (This would be connected to the main PatternEngine)
            return {
                'id': message_id,
                'status': 'success',
                'result': {'processed': True, 'command': command},
                'timestamp': time.time()
            }
            
        except Exception as e:
            logger.error(f"Optimized message processing error: {e}")
            return {
                'status': 'error',
                'error': str(e),
                'timestamp': time.time()
            }
    
    def track_latency(self, latency_ms: float):
        """Track latency for performance monitoring"""
        self.latency_samples.append(latency_ms)
        
        # Keep only recent samples
        if len(self.latency_samples) > self.max_samples:
            self.latency_samples = self.latency_samples[-self.max_samples:]
    
    def get_average_latency(self) -> float:
        """Get average latency in milliseconds"""
        if not self.latency_samples:
            return 0.0
        return sum(self.latency_samples) / len(self.latency_samples)
    
    def get_latency_stats(self) -> Dict[str, float]:
        """Get detailed latency statistics"""
        if not self.latency_samples:
            return {'avg': 0.0, 'min': 0.0, 'max': 0.0, 'p95': 0.0, 'p99': 0.0}
        
        sorted_samples = sorted(self.latency_samples)
        return {
            'avg': sum(sorted_samples) / len(sorted_samples),
            'min': sorted_samples[0],
            'max': sorted_samples[-1],
            'p95': sorted_samples[int(len(sorted_samples) * 0.95)],
            'p99': sorted_samples[int(len(sorted_samples) * 0.99)],
        }

# Singleton instance for global access
optimized_server = OptimizedSocketServer()
