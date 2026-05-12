#!/usr/bin/env python3
"""
Engine X (Dark Zero) - Python Game Engine Layer
2D Game Engine with Physics, AI, and Real-time Processing
"""

import asyncio
import msgpack
import socket
import time
import logging
from typing import Dict, Any, Optional
from datetime import datetime

# Import game engine components
from game_engine import GameEngine, game_engine
from optimized_socket import optimized_server

# Configure logging
logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

class GameSocketServer:
    """Game-optimized socket server"""
    
    def __init__(self, host='127.0.0.1', port=8765):
        self.host = host
        self.port = port
        self.server = None
        
    async def start(self):
        """Start the game socket server"""
        # Initialize game engine
        game_engine.initialize_game()
        
        # Start optimized socket server
        self.server = await asyncio.start_server(
            self.handle_game_client,
            self.host,
            self.port,
            reuse_address=True,
            reuse_port=True,
        )
        
        logger.info(f"Game Engine Server started on {self.host}:{self.port}")
        
        async with self.server:
            await self.server.serve_forever()
    
    async def handle_game_client(self, reader: asyncio.StreamReader, writer: asyncio.StreamWriter):
        """Handle game client connections"""
        client_id = f"{writer.get_extra_info('peername')}"
        logger.info(f"Game client connected: {client_id}")
        
        # Optimize socket for game communication
        sock = writer.get_extra_info('socket')
        if sock:
            sock.setsockopt(socket.IPPROTO_TCP, socket.TCP_NODELAY, 1)
            sock.setsockopt(socket.SOL_SOCKET, socket.SO_KEEPALIVE, 1)
        
        unpacker = msgpack.Unpacker(raw=False, use_list=False, strict_map_key=False)
        
        try:
            while True:
                data = await reader.read(8192)  # 8KB buffer for game data
                if not data:
                    break
                
                start_time = time.perf_counter()
                
                unpacker.feed(data)
                
                for unpacked in unpacker:
                    response = await self.process_game_message(unpacked, client_id)
                    
                    # Send response immediately for minimal latency
                    packed_response = msgpack.packb(response, use_bin_type=True)
                    writer.write(packed_response)
                    await writer.drain()
                    
                    # Track latency
                    latency = (time.perf_counter() - start_time) * 1000
                    if latency > 10:  # Log if >10ms
                        logger.warning(f"High latency: {latency:.2f}ms")
                    
        except asyncio.CancelledError:
            pass
        except Exception as e:
            logger.error(f"Game client handler error: {e}")
        finally:
            writer.close()
            await writer.wait_closed()
            logger.info(f"Game client disconnected: {client_id}")
    
    async def process_game_message(self, message: Dict[str, Any], client_id: str) -> Dict[str, Any]:
        """Process game messages"""
        try:
            command = message.get('command', '')
            message_id = message.get('id', f"{client_id}_{int(time.time() * 1000000)}")
            
            # Route to appropriate handler
            if command == 'game_update':
                return await self.handle_game_update(message, message_id)
            elif command == 'ping':
                return {
                    'id': message_id,
                    'status': 'success',
                    'result': {'pong': True, 'timestamp': time.time()}
                }
            elif command == 'health_check':
                return await self.handle_health_check(message_id)
            else:
                return {
                    'id': message_id,
                    'status': 'error',
                    'error': f'Unknown command: {command}'
                }
                
        except Exception as e:
            logger.error(f"Game message processing error: {e}")
            return {
                'status': 'error',
                'error': str(e),
                'timestamp': datetime.now().isoformat()
            }
    
    async def handle_game_update(self, message: Dict[str, Any], message_id: str) -> Dict[str, Any]:
        """Handle game state updates"""
        try:
            game_state = message.get('data', {})
            
            # Update game engine
            response = game_engine.update_game(game_state)
            
            # Add message ID to response
            response['id'] = message_id
            
            return response
            
        except Exception as e:
            logger.error(f"Game update error: {e}")
            return {
                'id': message_id,
                'status': 'error',
                'error': str(e)
            }
    
    async def handle_health_check(self, message_id: str) -> Dict[str, Any]:
        """Handle health check requests"""
        return {
            'id': message_id,
            'status': 'success',
            'result': {
                'status': 'healthy',
                'engine_fps': game_engine.fps,
                'memory_usage': game_engine.memory_usage,
                'object_count': len(game_engine.game_objects),
                'uptime': time.time()
            }
        }

async def main():
    """Main entry point for Game Engine"""
    server = GameSocketServer()
    
    try:
        await server.start()
    except KeyboardInterrupt:
        logger.info("Shutting down Game Engine...")
    except Exception as e:
        logger.error(f"Game Engine error: {e}")

if __name__ == "__main__":
    asyncio.run(main())
        
        logger.info(f"Socket server started on {self.host}:{self.port}")
        
        async with self.server:
            await self.server.serve_forever()
    
    async def handle_client(self, reader: asyncio.StreamReader, writer: asyncio.StreamWriter):
        """Handle client connections"""
        client_id = f"{writer.get_extra_info('peername')}"
        logger.info(f"Client connected: {client_id}")
        
        unpacker = msgpack.Unpacker(raw=False)
        
        try:
            while True:
                data = await reader.read(4096)
                if not data:
                    break
                
                unpacker.feed(data)
                
                for unpacked in unpacker:
                    response = await self.process_message(unpacked, client_id)
                    
                    # Send response
                    packed_response = msgpack.packb(response)
                    writer.write(packed_response)
                    await writer.drain()
                    
        except asyncio.CancelledError:
            pass
        except Exception as e:
            logger.error(f"Client handler error: {e}")
        finally:
            writer.close()
            await writer.wait_closed()
            logger.info(f"Client disconnected: {client_id}")
    
    async def process_message(self, message: Dict[str, Any], client_id: str) -> Dict[str, Any]:
        """Process incoming message"""
        try:
            # Create processing request
            request = ProcessingRequest(
                id=message.get('id', f"{client_id}_{int(time.time() * 1000)}"),
                command=message.get('command', 'default'),
                data=message.get('data', {}),
                timestamp=time.time()
            )
            
            # Process request
            response = await self.pattern_engine.process_request(request)
            
            return response
            
        except Exception as e:
            logger.error(f"Message processing error: {e}")
            return {
                'status': 'error',
                'error': str(e),
                'timestamp': datetime.now().isoformat()
            }

async def main():
    """Main entry point"""
    server = SocketServer()
    
    try:
        await server.start()
    except KeyboardInterrupt:
        logger.info("Shutting down server...")
    except Exception as e:
        logger.error(f"Server error: {e}")

if __name__ == "__main__":
    asyncio.run(main())
