import psycopg
import json
from datetime import datetime, timedelta

class EventsDB:
    def __init__(self):
        # TODO: Modify to use separate connection strings for primary and replicas
        # Primary: postgresql://postgres:postgres@localhost:5432/events_db
        # Replica1: postgresql://postgres:postgres@localhost:5433/events_db
        # Replica2: postgresql://postgres:postgres@localhost:5434/events_db
        self.conn_str = "postgresql://postgres:postgres@localhost:5432/events_db"

    def record_event(self, event_type: str, user_id: int, metadata: dict = None):
        """Write operation - records a new event
        TODO: Must use primary database for writes"""
        if metadata is None:
            metadata = {}
        
        with psycopg.connect(self.conn_str) as conn:
            with conn.cursor() as cur:
                cur.execute(
                    "INSERT INTO events (event_type, user_id, metadata) VALUES (%s, %s, %s) RETURNING id",
                    (event_type, user_id, json.dumps(metadata))
                )
                return cur.fetchone()[0]

    def get_recent_events(self, hours: int = 24):
        """Read operation - gets events from last N hours
        TODO: Can use read replica"""
        with psycopg.connect(self.conn_str) as conn:
            with conn.cursor() as cur:
                cur.execute(
                    "SELECT * FROM events WHERE event_time >= %s ORDER BY event_time DESC",
                    (datetime.now() - timedelta(hours=hours),)
                )
                return cur.fetchall()

    def get_user_activity(self, user_id: int):
        """Read operation - gets all events for a specific user
        TODO: Can use read replica"""
        with psycopg.connect(self.conn_str) as conn:
            with conn.cursor() as cur:
                cur.execute(
                    "SELECT event_type, COUNT(*) FROM events WHERE user_id = %s GROUP BY event_type",
                    (user_id,)
                )
                return cur.fetchall()

    def get_monthly_stats(self):
        """Read operation - gets event counts by type for current month
        TODO: Can use read replica"""
        with psycopg.connect(self.conn_str) as conn:
            with conn.cursor() as cur:
                cur.execute(
                    """SELECT 
                        event_type, 
                        COUNT(*) as count,
                        COUNT(DISTINCT user_id) as unique_users
                    FROM events 
                    WHERE date_trunc('month', event_time) = date_trunc('month', CURRENT_TIMESTAMP)
                    GROUP BY event_type"""
                )
                return cur.fetchall()
