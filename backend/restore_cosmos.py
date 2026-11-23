"""
Cosmos DB MongoDB API Restore Script.

Usage:
  python restore_cosmos.py <CONNECTION_STRING> <BACKUP_DB_DIR> [TARGET_DB_NAME]

Example:
  python restore_cosmos.py "<CONN_STRING>" "c:/Users/tarun/Downloads/Social-studying-app/database_backups/cosmos_backup_20261120_122257/ten_smoke001_shared"
"""

import os
import sys
import time
from pymongo import MongoClient
from bson import json_util

def restore_database(conn_str: str, backup_db_dir: str, target_db_name: str = None):
    if not os.path.isdir(backup_db_dir):
        print(f"Error: {backup_db_dir} is not a valid directory.")
        return

    # If target_db_name not provided, use the folder name
    if not target_db_name:
        target_db_name = os.path.basename(os.path.normpath(backup_db_dir))

    print(f"Connecting to Cosmos DB to restore into database: '{target_db_name}'...")
    client = MongoClient(conn_str)
    db = client[target_db_name]

    jsonl_files = [f for f in os.listdir(backup_db_dir) if f.endswith(".jsonl")]
    if not jsonl_files:
        print(f"No .jsonl files found in {backup_db_dir}")
        return

    print(f"Found {len(jsonl_files)} collections to restore.")

    for file_name in jsonl_files:
        col_name = file_name[:-6]  # strip '.jsonl'
        file_path = os.path.join(backup_db_dir, file_name)
        col = db[col_name]

        print(f"\nRestoring collection '{col_name}' from {file_name}...")
        batch = []
        total_restored = 0

        with open(file_path, "r", encoding="utf-8") as f:
            for line in f:
                line = line.strip()
                if not line:
                    continue
                doc = json_util.loads(line)
                batch.append(doc)

                if len(batch) >= 50:
                    _insert_with_retry(col, batch)
                    total_restored += len(batch)
                    batch = []

            if batch:
                _insert_with_retry(col, batch)
                total_restored += len(batch)

        print(f"  -> Restored {total_restored} documents to '{col_name}'.")

    print(f"\n=== RESTORE COMPLETE for database '{target_db_name}' ===")

def _insert_with_retry(collection, documents, max_retries=5):
    for attempt in range(max_retries):
        try:
            collection.insert_many(documents, ordered=False)
            return
        except Exception as e:
            # 16500 is Cosmos DB 429 RequestRateTooLarge
            if "16500" in str(e) or "RequestRateTooLarge" in str(e):
                time.sleep(1.0 * (attempt + 1))
                continue
            elif "E11000" in str(e) or "duplicate key" in str(e):
                # Document already exists; ignore duplicate key
                return
            else:
                print(f"Warning during insert: {e}")
                return

if __name__ == "__main__":
    if len(sys.argv) < 3:
        print("Usage: python restore_cosmos.py <CONNECTION_STRING> <BACKUP_DB_DIR> [TARGET_DB_NAME]")
        sys.exit(1)

    connection_string = sys.argv[1]
    db_backup_directory = sys.argv[2]
    target_database = sys.argv[3] if len(sys.argv) > 3 else None

    restore_database(connection_string, db_backup_directory, target_database)
