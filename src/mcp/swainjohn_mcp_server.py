import json
import os
import sys
import psycopg2

print("[*] Launching SWAINJOHN GSA/SI Hackathon MCP Framework v3.0...")

def get_db_connection():
    return psycopg2.connect(dbname="swainjohn_db", port=5432)

def tool_query_ledger_metrics():
    """Fetches immediate pipeline counts for ledger records and active spatial coordinate nodes."""
    try:
        conn = get_db_connection()
        cur = conn.cursor()
        cur.execute("SELECT COUNT(*) FROM ledger_transactions;")
        tx_count = cur.fetchone()[0]
        cur.execute("SELECT COUNT(*) FROM spatial_attribute_nodes;")
        node_count = cur.fetchone()[0]
        cur.close()
        conn.close()
        return {
            "status": "SUCCESS",
            "ledger_transactions_total": tx_count,
            "spatial_nodes_total": node_count
        }
    except Exception as e:
        return {"status": "ERROR", "message": str(e)}

def tool_search_parcel_apn(target_apn):
    """Searches the database for a specific parcel APN number."""
    try:
        conn = get_db_connection()
        cur = conn.cursor()
        query = """
            SELECT node_id, transaction_id, jurisdiction_code, parcel_apn, ST_AsText(boundary_geometry) 
            FROM spatial_attribute_nodes 
            WHERE parcel_apn LIKE %s LIMIT 5;
        """
        cur.execute(query, (f"%{target_apn}%",))
        rows = cur.fetchall()
        cur.close()
        conn.close()
        
        results = []
        for row in rows:
            results.append({
                "node_id": row[0], "transaction_id": row[1],
                "jurisdiction_code": row[2], "parcel_apn": row[3],
                "coordinates_wkt": row[4]
            })
        return {"status": "SUCCESS", "matches_found": len(results), "records": results}
    except Exception as e:
        return {"status": "ERROR", "message": str(e)}

def tool_search_radius_meters(lon, lat, radius_meters=50000):
    """Finds all ledger parcels within a specific radial distance (meters) of a target coordinate point."""
    try:
        conn = get_db_connection()
        cur = conn.cursor()
        query = """
            SELECT node_id, parcel_apn, jurisdiction_code, ST_AsText(boundary_geometry),
                   ST_Distance(boundary_geometry::geography, ST_SetSRID(ST_MakePoint(%s, %s), 4326)::geography) as distance_meters
            FROM spatial_attribute_nodes
            WHERE ST_DWithin(boundary_geometry::geography, ST_SetSRID(ST_MakePoint(%s, %s), 4326)::geography, %s)
            ORDER BY distance_meters ASC LIMIT 5;
        """
        cur.execute(query, (lon, lat, lon, lat, radius_meters))
        rows = cur.fetchall()
        cur.close()
        conn.close()
        
        results = []
        for row in rows:
            results.append({
                "node_id": row[0],
                "parcel_apn": row[1],
                "jurisdiction_code": row[2],
                "coordinates_wkt": row[3],
                "distance_calculated_meters": round(row[4], 2)
            })
        return {"status": "SUCCESS", "nodes_in_radius": len(results), "records": results}
    except Exception as e:
        return {"status": "ERROR", "message": str(e)}

if __name__ == "__main__":
    print("[+] Test Execution of MCP Tool Hook Result:")
    print(json.dumps(tool_query_ledger_metrics(), indent=2))
    
    print("\n[+] Testing Spatial Radial Lookup (Searching within 100km of San Diego Core -117.16, 32.71):")
    print(json.dumps(tool_search_radius_meters(-117.16, 32.71, 100000), indent=2))
