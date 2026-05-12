#!/usr/bin/env python3
"""
Engine X - Python Game Engine Layer
2D Game Engine with Physics, AI, and Performance Optimization
"""

import asyncio
import msgpack
import time
import math
import random
from typing import Dict, Any, List, Tuple
from dataclasses import dataclass
from datetime import datetime

@dataclass
class GameObject:
    """Game object data structure"""
    id: str
    type: str
    x: float
    y: float
    vx: float = 0.0
    vy: float = 0.0
    size: float = 20.0
    health: float = 100.0
    color: str = "white"
    
class PhysicsEngine:
    """2D Physics Engine for game objects"""
    
    def __init__(self):
        self.gravity = 0.5
        self.friction = 0.98
        self.bounce_damping = 0.8
        self.world_bounds = {'width': 800, 'height': 600}
        
    def update_physics(self, game_objects: List[GameObject], dt: float = 1.0/60.0):
        """Update physics for all game objects"""
        for obj in game_objects:
            # Apply gravity to certain object types
            if obj.type in ['player', 'enemy']:
                obj.vy += self.gravity * dt * 60.0
            
            # Apply friction
            obj.vx *= self.friction
            obj.vy *= self.friction
            
            # Update position
            obj.x += obj.vx * dt * 60.0
            obj.y += obj.vy * dt * 60.0
            
            # Handle world boundaries
            self._handle_boundaries(obj)
    
    def _handle_boundaries(self, obj: GameObject):
        """Handle collision with world boundaries"""
        if obj.x - obj.size < 0:
            obj.x = obj.size
            obj.vx = abs(obj.vx) * self.bounce_damping
        elif obj.x + obj.size > self.world_bounds['width']:
            obj.x = self.world_bounds['width'] - obj.size
            obj.vx = -abs(obj.vx) * self.bounce_damping
            
        if obj.y - obj.size < 0:
            obj.y = obj.size
            obj.vy = abs(obj.vy) * self.bounce_damping
        elif obj.y + obj.size > self.world_bounds['height']:
            obj.y = self.world_bounds['height'] - obj.size
            obj.vy = -abs(obj.vy) * self.bounce_damping
    
    def check_collision(self, obj1: GameObject, obj2: GameObject) -> bool:
        """Check collision between two objects"""
        distance = math.sqrt((obj1.x - obj2.x)**2 + (obj1.y - obj2.y)**2)
        return distance < (obj1.size + obj2.size)
    
    def resolve_collision(self, obj1: GameObject, obj2: GameObject):
        """Resolve collision between two objects"""
        # Calculate collision vector
        dx = obj2.x - obj1.x
        dy = obj2.y - obj1.y
        distance = math.sqrt(dx**2 + dy**2)
        
        if distance == 0:
            return
        
        # Normalize collision vector
        dx /= distance
        dy /= distance
        
        # Calculate relative velocity
        dvx = obj2.vx - obj1.vx
        dvy = obj2.vy - obj1.vy
        
        # Calculate relative velocity in collision normal direction
        speed = dvx * dx + dvy * dy
        
        if speed < 0:
            return
        
        # Calculate impulse
        impulse = 2 * speed / 2  # Equal mass assumption
        
        # Apply impulse to velocities
        obj1.vx += impulse * dx * self.bounce_damping
        obj1.vy += impulse * dy * self.bounce_damping
        obj2.vx -= impulse * dx * self.bounce_damping
        obj2.vy -= impulse * dy * self.bounce_damping
        
        # Separate objects
        overlap = (obj1.size + obj2.size) - distance
        separate_x = dx * overlap * 0.5
        separate_y = dy * overlap * 0.5
        
        obj1.x -= separate_x
        obj1.y -= separate_y
        obj2.x += separate_x
        obj2.y += separate_y

class AIController:
    """AI Controller for enemy behavior"""
    
    def __init__(self):
        self.behaviors = {
            'chase': self._chase_behavior,
            'patrol': self._patrol_behavior,
            'flee': self._flee_behavior,
        }
        self.patrol_points = []
        self.current_patrol_index = 0
        
    def update_ai(self, enemies: List[GameObject], player: GameObject, dt: float = 1.0/60.0):
        """Update AI behavior for all enemies"""
        for enemy in enemies:
            if enemy.type != 'enemy':
                continue
                
            # Choose behavior based on distance to player
            distance = self._calculate_distance(enemy, player)
            
            if distance < 200:
                self._chase_behavior(enemy, player, dt)
            elif distance < 400:
                self._patrol_behavior(enemy, player, dt)
            else:
                self._flee_behavior(enemy, player, dt)
    
    def _chase_behavior(self, enemy: GameObject, player: GameObject, dt: float):
        """Chase the player"""
        dx = player.x - enemy.x
        dy = player.y - enemy.y
        distance = math.sqrt(dx**2 + dy**2)
        
        if distance > 0:
            # Move towards player
            speed = 3.0
            enemy.vx = (dx / distance) * speed
            enemy.vy = (dy / distance) * speed
    
    def _patrol_behavior(self, enemy: GameObject, player: GameObject, dt: float):
        """Patrol around the area"""
        if not self.patrol_points:
            # Generate patrol points
            self.patrol_points = [
                (100, 100), (700, 100), (700, 500), (100, 500)
            ]
        
        target = self.patrol_points[self.current_patrol_index]
        dx = target[0] - enemy.x
        dy = target[1] - enemy.y
        distance = math.sqrt(dx**2 + dy**2)
        
        if distance < 50:
            # Reached patrol point, move to next
            self.current_patrol_index = (self.current_patrol_index + 1) % len(self.patrol_points)
        else:
            # Move towards patrol point
            speed = 2.0
            enemy.vx = (dx / distance) * speed
            enemy.vy = (dy / distance) * speed
    
    def _flee_behavior(self, enemy: GameObject, player: GameObject, dt: float):
        """Flee from the player"""
        dx = enemy.x - player.x
        dy = enemy.y - player.y
        distance = math.sqrt(dx**2 + dy**2)
        
        if distance > 0:
            # Move away from player
            speed = 1.5
            enemy.vx = (dx / distance) * speed
            enemy.vy = (dy / distance) * speed
    
    def _calculate_distance(self, obj1: GameObject, obj2: GameObject) -> float:
        """Calculate distance between two objects"""
        return math.sqrt((obj1.x - obj2.x)**2 + (obj1.y - obj2.y)**2)

class GameEngine:
    """Main Game Engine coordinating all systems"""
    
    def __init__(self):
        self.physics_engine = PhysicsEngine()
        self.ai_controller = AIController()
        self.game_objects: List[GameObject] = []
        self.player: GameObject = None
        self.particles: List[Dict] = []
        
        # Performance metrics
        self.fps = 60.0
        self.frame_time = 0.0
        self.memory_usage = 0.0
        self.last_update_time = time.time()
        
        # Game state
        self.is_running = False
        self.score = 0
        self.level = 1
        
    def initialize_game(self):
        """Initialize the game with default objects"""
        # Create player
        self.player = GameObject(
            id="player",
            type="player",
            x=400.0,
            y=300.0,
            size=30.0,
            color="blue"
        )
        
        # Create initial enemies
        for i in range(3):
            enemy = GameObject(
                id=f"enemy_{i}",
                type="enemy",
                x=random.uniform(100, 700),
                y=random.uniform(100, 500),
                size=25.0,
                color="red"
            )
            self.game_objects.append(enemy)
        
        # Create collectibles
        for i in range(5):
            coin = GameObject(
                id=f"coin_{i}",
                type="coin",
                x=random.uniform(100, 700),
                y=random.uniform(100, 500),
                size=15.0,
                color="yellow"
            )
            self.game_objects.append(coin)
        
        self.is_running = True
    
    def update_game(self, game_state: Dict[str, Any]) -> Dict[str, Any]:
        """Update game based on client state"""
        start_time = time.perf_counter()
        
        try:
            # Update player position from client
            if 'player' in game_state:
                self._update_player_from_client(game_state['player'])
            
            # Update game objects from client
            if 'objects' in game_state:
                self._update_objects_from_client(game_state['objects'])
            
            # Update particles from client
            if 'particles' in game_state:
                self.particles = game_state['particles']
            
            # Run physics simulation
            self.physics_engine.update_physics(self.game_objects)
            
            # Run AI updates
            enemies = [obj for obj in self.game_objects if obj.type == 'enemy']
            self.ai_controller.update_ai(enemies, self.player)
            
            # Check collisions
            self._check_collisions()
            
            # Update particles
            self._update_particles()
            
            # Calculate performance metrics
            self.frame_time = time.perf_counter() - start_time
            self.fps = 1.0 / self.frame_time if self.frame_time > 0 else 60.0
            
            # Simulate memory usage (in MB)
            self.memory_usage = len(self.game_objects) * 0.5 + len(self.particles) * 0.1
            
            # Return updated state
            return self._create_game_response()
            
        except Exception as e:
            return {
                'status': 'error',
                'error': str(e),
                'timestamp': datetime.now().isoformat()
            }
    
    def _update_player_from_client(self, player_data: Dict[str, Any]):
        """Update player state from client data"""
        if self.player:
            self.player.x = player_data.get('x', self.player.x)
            self.player.y = player_data.get('y', self.player.y)
            self.player.vx = player_data.get('vx', self.player.vx)
            self.player.vy = player_data.get('vy', self.player.vy)
    
    def _update_objects_from_client(self, objects_data: List[Dict[str, Any]]):
        """Update game objects from client data"""
        # Sync objects with client state
        client_object_ids = {obj['id'] for obj in objects_data}
        
        # Remove objects that no longer exist on client
        self.game_objects = [obj for obj in self.game_objects if obj.id in client_object_ids]
        
        # Update existing objects or add new ones
        for obj_data in objects_data:
            existing_obj = next((obj for obj in self.game_objects if obj.id == obj_data['id']), None)
            
            if existing_obj:
                # Update existing object
                existing_obj.x = obj_data.get('x', existing_obj.x)
                existing_obj.y = obj_data.get('y', existing_obj.y)
                existing_obj.vx = obj_data.get('vx', existing_obj.vx)
                existing_obj.vy = obj_data.get('vy', existing_obj.vy)
            else:
                # Add new object
                new_obj = GameObject(
                    id=obj_data['id'],
                    type=obj_data.get('type', 'unknown'),
                    x=obj_data.get('x', 0),
                    y=obj_data.get('y', 0),
                    vx=obj_data.get('vx', 0),
                    vy=obj_data.get('vy', 0),
                    size=obj_data.get('size', 20.0),
                    color=obj_data.get('color', 'white')
                )
                self.game_objects.append(new_obj)
    
    def _check_collisions(self):
        """Check and handle collisions"""
        if not self.player:
            return
        
        # Check player collisions
        for obj in self.game_objects:
            if self.physics_engine.check_collision(self.player, obj):
                if obj.type == 'coin':
                    # Collect coin
                    self.score += 10
                    self._create_collect_effect(obj.x, obj.y)
                    self.game_objects.remove(obj)
                elif obj.type == 'enemy':
                    # Hit enemy
                    self._create_hit_effect(self.player.x, self.player.y)
                    self.score -= 5
                    # Reset player position
                    self.player.x = 400.0
                    self.player.y = 300.0
                    self.player.vx = 0.0
                    self.player.vy = 0.0
        
        # Check enemy-enemy collisions
        enemies = [obj for obj in self.game_objects if obj.type == 'enemy']
        for i, enemy1 in enumerate(enemies):
            for enemy2 in enemies[i+1:]:
                if self.physics_engine.check_collision(enemy1, enemy2):
                    self.physics_engine.resolve_collision(enemy1, enemy2)
    
    def _update_particles(self):
        """Update particle effects"""
        # Update existing particles
        for particle in self.particles[:]:
            particle['life'] = particle.get('life', 0) - 1
            if particle['life'] <= 0:
                self.particles.remove(particle)
    
    def _create_collect_effect(self, x: float, y: float):
        """Create particle effect for collecting items"""
        for _ in range(10):
            particle = {
                'x': x + random.uniform(-10, 10),
                'y': y + random.uniform(-10, 10),
                'vx': random.uniform(-3, 3),
                'vy': random.uniform(-3, 3),
                'life': 30,
                'color': 'yellow'
            }
            self.particles.append(particle)
    
    def _create_hit_effect(self, x: float, y: float):
        """Create particle effect for hits"""
        for _ in range(8):
            particle = {
                'x': x + random.uniform(-15, 15),
                'y': y + random.uniform(-15, 15),
                'vx': random.uniform(-4, 4),
                'vy': random.uniform(-4, 4),
                'life': 25,
                'color': 'red'
            }
            self.particles.append(particle)
    
    def _create_game_response(self) -> Dict[str, Any]:
        """Create response with updated game state"""
        return {
            'status': 'success',
            'result': {
                'python_fps': self.fps,
                'memory_usage': self.memory_usage,
                'score': self.score,
                'level': self.level,
                'object_count': len(self.game_objects),
                'particle_count': len(self.particles),
                'physics_updates': len(self.game_objects),
                'ai_updates': len([obj for obj in self.game_objects if obj.type == 'enemy']),
            },
            'timestamp': datetime.now().isoformat()
        }

# Global game engine instance
game_engine = GameEngine()
