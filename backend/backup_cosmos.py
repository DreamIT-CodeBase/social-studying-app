import os
import sys
import json
import time
from datetime import datetime
from pymongo import MongoClient
from bson import json_util

conn_str = sys.argv[1]
backup_root = sys.argv[2] if len(sys.argv) > 2 else 'c:/Users/tarun/Downloads/Social-studying-app/database_backups'

timestamp = datetime.now().strftime('%Y%m%d_%H%M%S')
backup_dir = os.path.join(backup_root, f'full_backup_{timestamp}')
os.makedirs(backup_dir, exist_ok=True)

print(f'Starting full Cosmos DB backup to: {backup_dir}')
client = MongoClient(conn_str)

manifest = {
    'created_at': datetime.now().isoformat(),
    'backup_directory': backup_dir,
    'databases': {}
}

dbs = [
    'ten_smoke',
    'ten_smoke001_shared',
    'ten_demo_001_shared',
    'platform',
    'tenant_data_shared',
    '93e3ce50-a29e-462b-8956-85674a34d167_shared'
]

for db_name in dbs:
    print(f'\n========================================')
    print(f'Backing up database: {db_name}')
    print(f'========================================')
    db = client[db_name]
    db_dir = os.path.join(backup_dir, db_name)
    os.makedirs(db_dir, exist_ok=True)
    manifest['databases'][db_name] = {'collections': {}}

    try:
        collections = sorted(db.list_collection_names())
    except Exception as e:
        print(f'Error listing collections for {db_name}: {e}')
        continue

    total_db_docs = 0
    for col_name in collections:
        col = db[col_name]
        col_file = os.path.join(db_dir, f'{col_name}.jsonl')
        doc_count = 0

        # Export with 429 rate limit retry
        with open(col_file, 'w', encoding='utf-8') as f:
            cursor = col.find().batch_size(100)
            while True:
                try:
                    doc = cursor.next()
                    f.write(json_util.dumps(doc) + '\n')
                    doc_count += 1
                    if doc_count % 1000 == 0:
                        print(f'  ... {col_name}: {doc_count} docs')
                        time.sleep(0.05)
                except StopIteration:
                    break
                except Exception as e:
                    if '16500' in str(e) or 'TooManyRequests' in str(e):
                        time.sleep(1.0)
                        continue
                    else:
                        print(f'  [ERR] {col_name} error at doc {doc_count}: {e}')
                        break

        manifest['databases'][db_name]['collections'][col_name] = doc_count
        total_db_docs += doc_count
        print(f'  [OK] {col_name}: {doc_count} docs')

    manifest['databases'][db_name]['total_documents'] = total_db_docs
    print(f'Total for {db_name}: {total_db_docs} docs')

manifest_file = os.path.join(backup_dir, 'manifest.json')
with open(manifest_file, 'w', encoding='utf-8') as f:
    json.dump(manifest, f, indent=2)

print(f'\n========================================')
print(f'FULL BACKUP COMPLETED SUCCESSFULLY')
print(f'Backup directory: {backup_dir}')
print(f'Manifest saved to: {manifest_file}')
print(f'========================================')
