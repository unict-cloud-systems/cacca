from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
import redis

app = FastAPI(title="C.A.C.C.A API", description="API for counting people in a room using sensors.")

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_methods=["*"],
    allow_headers=["*"],
)

cache = redis.Redis(host='redis', port=6379, decode_responses=True)

@app.get("/rooms")
def get_all_rooms():
    """Return all known rooms and their current counts."""
    keys = cache.keys("tot:*")
    rooms = [{"room": k[4:], "current_people": int(cache.get(k) or 0)} for k in sorted(keys)]
    return {"rooms": rooms}

@app.get("/")
def get_room_totals(room: str = "default"):
    """API to get the current total number of people in a room"""
    key = f"tot:{room}"
    count = cache.get(key) or 0
    return {"room": room, "current_people": int(count)}

@app.post("/entry")
def sensor_entry(room: str = "default"):
    """API to add a person to the room."""
    key = f"tot:{room}"
    count = cache.incr(key)
    return {"room": room, "action": "entry", "updated_total": count}

@app.post("/exit")
def sensor_exit(room: str = "default"):
    """API to remove a person from the room."""
    key = f"tot:{room}"
    # Prevent negative numbers in case a sensor misfires
    current = int(cache.get(key) or 0)
    if current > 0:
        count = cache.decr(key)
    else:
        count = 0
    return {"room": room, "action": "exit", "updated_total": count}