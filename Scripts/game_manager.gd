extends Node

enum EnemyTypes {Follow, Ambush, Patrol, Random}
enum EnemyStates {Default, Chase, Flee, Respawn}
const TILESIZE = 32
const HALFTILE = 16
const HALFTILEVECT = Vector2i(16, 16)
const OFFSET = 64
const OFFSET_VECT = Vector2i(64, 64)

var SpawnMarker = null
