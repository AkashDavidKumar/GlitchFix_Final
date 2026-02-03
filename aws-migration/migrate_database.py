#!/usr/bin/env python3
"""
Database Migration and Optimization Script for AWS RDS
Handles schema updates, data migration, and performance tuning
"""

import mysql.connector
from mysql.connector import Error
import configparser
import os
import sys
import json
from datetime import datetime

class DatabaseMigrator:
    def __init__(self, local_config_path, aws_config_path):
        self.local_config = configparser.ConfigParser()
        self.aws_config = configparser.ConfigParser()
        
        self.local_config.read(local_config_path)
        self.aws_config.read(aws_config_path)
        
        self.local_conn = None
        self.aws_conn = None
    
    def connect_local(self):
        """Connect to local MySQL database"""
        try:
            self.local_conn = mysql.connector.connect(
                host=self.local_config['mysql']['host'],
                port=int(self.local_config['mysql']['port']),
                database=self.local_config['mysql']['database'],
                user=self.local_config['mysql']['user'],
                password=self.local_config['mysql']['password'],
                charset=self.local_config['mysql']['charset']
            )
            print("✅ Connected to local database")
            return True
        except Error as e:
            print(f"❌ Error connecting to local database: {e}")
            return False
    
    def connect_aws(self):
        """Connect to AWS RDS database"""
        try:
            self.aws_conn = mysql.connector.connect(
                host=self.aws_config['mysql']['host'],
                port=int(self.aws_config['mysql']['port']),
                database=self.aws_config['mysql']['database'],
                user=self.aws_config['mysql']['user'],
                password=self.aws_config['mysql']['password'],
                charset=self.aws_config['mysql']['charset']
            )
            print("✅ Connected to AWS RDS database")
            return True
        except Error as e:
            print(f"❌ Error connecting to AWS RDS: {e}")
            return False
    
    def export_schema(self):
        """Export schema from local database"""
        if not self.connect_local():
            return False
        
        try:
            cursor = self.local_conn.cursor()
            
            # Get all tables
            cursor.execute("SHOW TABLES")
            tables = [table[0] for table in cursor.fetchall()]
            
            schema_sql = []
            
            for table in tables:
                # Get CREATE TABLE statement
                cursor.execute(f"SHOW CREATE TABLE {table}")
                result = cursor.fetchone()
                schema_sql.append(result[1])
                schema_sql.append("")  # Empty line between tables
            
            # Save schema to file
            with open('schema_export.sql', 'w') as f:
                f.write('\n'.join(schema_sql))
            
            print(f"✅ Schema exported for {len(tables)} tables")
            cursor.close()
            return True
            
        except Error as e:
            print(f"❌ Error exporting schema: {e}")
            return False
    
    def export_data(self, batch_size=1000):
        """Export data from local database in batches"""
        if not self.connect_local():
            return False
        
        try:
            cursor = self.local_conn.cursor()
            
            # Get all tables
            cursor.execute("SHOW TABLES")
            tables = [table[0] for table in cursor.fetchall()]
            
            export_data = {}
            
            for table in tables:
                print(f"📊 Exporting data from {table}...")
                
                # Get total count
                cursor.execute(f"SELECT COUNT(*) FROM {table}")
                total_rows = cursor.fetchone()[0]
                
                if total_rows == 0:
                    export_data[table] = []
                    continue
                
                # Get column names
                cursor.execute(f"DESCRIBE {table}")
                columns = [col[0] for col in cursor.fetchall()]
                
                # Export data in batches
                table_data = []
                offset = 0
                
                while offset < total_rows:
                    cursor.execute(f"SELECT * FROM {table} LIMIT {batch_size} OFFSET {offset}")
                    batch = cursor.fetchall()
                    
                    for row in batch:
                        # Convert datetime objects to strings
                        row_dict = {}
                        for i, value in enumerate(row):
                            if isinstance(value, datetime):
                                row_dict[columns[i]] = value.isoformat()
                            else:
                                row_dict[columns[i]] = value
                        table_data.append(row_dict)
                    
                    offset += batch_size
                    print(f"   Exported {min(offset, total_rows)}/{total_rows} rows")
                
                export_data[table] = table_data
                print(f"✅ Exported {len(table_data)} rows from {table}")
            
            # Save data to JSON file
            with open('data_export.json', 'w') as f:
                json.dump(export_data, f, indent=2, default=str)
            
            print("✅ Data export completed")
            cursor.close()
            return True
            
        except Error as e:
            print(f"❌ Error exporting data: {e}")
            return False
    
    def import_schema(self):
        """Import schema to AWS RDS"""
        if not self.connect_aws():
            return False
        
        try:
            if not os.path.exists('schema_export.sql'):
                print("❌ Schema export file not found")
                return False
            
            cursor = self.aws_conn.cursor()
            
            with open('schema_export.sql', 'r') as f:
                schema_sql = f.read()
            
            # Split by CREATE TABLE statements
            statements = schema_sql.split('CREATE TABLE')
            
            for i, statement in enumerate(statements):
                if i == 0:  # Skip empty first part
                    continue
                
                full_statement = 'CREATE TABLE' + statement.strip()
                if full_statement.endswith(';'):
                    try:
                        cursor.execute(full_statement)
                        self.aws_conn.commit()
                        print(f"✅ Created table {i}")
                    except Error as e:
                        if "already exists" in str(e):
                            print(f"⚠️  Table {i} already exists, skipping")
                        else:
                            print(f"❌ Error creating table {i}: {e}")
            
            cursor.close()
            print("✅ Schema import completed")
            return True
            
        except Error as e:
            print(f"❌ Error importing schema: {e}")
            return False
    
    def import_data(self, batch_size=1000):
        """Import data to AWS RDS in batches"""
        if not self.connect_aws():
            return False
        
        try:
            if not os.path.exists('data_export.json'):
                print("❌ Data export file not found")
                return False
            
            with open('data_export.json', 'r') as f:
                export_data = json.load(f)
            
            cursor = self.aws_conn.cursor()
            
            for table, data in export_data.items():
                if not data:
                    print(f"⚠️  No data to import for {table}")
                    continue
                
                print(f"📊 Importing data to {table}...")
                
                # Get column names from first record
                columns = list(data[0].keys())
                placeholders = ', '.join(['%s'] * len(columns))
                
                # Prepare INSERT statement
                insert_sql = f"INSERT INTO {table} ({', '.join(columns)}) VALUES ({placeholders})"
                
                # Insert data in batches
                for i in range(0, len(data), batch_size):
                    batch = data[i:i + batch_size]
                    values = []
                    
                    for row in batch:
                        row_values = []
                        for col in columns:
                            value = row[col]
                            # Handle None values
                            if value is None:
                                row_values.append(None)
                            else:
                                row_values.append(value)
                        values.append(row_values)
                    
                    try:
                        cursor.executemany(insert_sql, values)
                        self.aws_conn.commit()
                        print(f"   Imported {min(i + batch_size, len(data))}/{len(data)} rows")
                    except Error as e:
                        if "Duplicate entry" in str(e):
                            print(f"⚠️  Duplicate entries found in batch {i//batch_size + 1}, skipping")
                        else:
                            print(f"❌ Error importing batch {i//batch_size + 1}: {e}")
                
                print(f"✅ Imported {len(data)} rows to {table}")
            
            cursor.close()
            print("✅ Data import completed")
            return True
            
        except Error as e:
            print(f"❌ Error importing data: {e}")
            return False
    
    def optimize_database(self):
        """Optimize AWS RDS database for production"""
        if not self.connect_aws():
            return False
        
        try:
            cursor = self.aws_conn.cursor()
            
            print("🔧 Optimizing database...")
            
            # Get all tables
            cursor.execute("SHOW TABLES")
            tables = [table[0] for table in cursor.fetchall()]
            
            optimization_queries = []
            
            # Add indexes for common queries
            optimization_queries.extend([
                # User authentication
                "CREATE INDEX IF NOT EXISTS idx_users_email ON users(email)",
                "CREATE INDEX IF NOT EXISTS idx_users_username ON users(username)",
                
                # Contest queries
                "CREATE INDEX IF NOT EXISTS idx_contests_status ON contests(status)",
                "CREATE INDEX IF NOT EXISTS idx_contests_start_time ON contests(start_time)",
                
                # Participant performance
                "CREATE INDEX IF NOT EXISTS idx_participants_contest_id ON participants(contest_id)",
                "CREATE INDEX IF NOT EXISTS idx_participants_user_id ON participants(user_id)",
                
                # Leaderboard queries
                "CREATE INDEX IF NOT EXISTS idx_leaderboard_contest_id ON leaderboard(contest_id)",
                "CREATE INDEX IF NOT EXISTS idx_leaderboard_score ON leaderboard(score)",
                
                # Activity logs
                "CREATE INDEX IF NOT EXISTS idx_activity_timestamp ON activity_logs(timestamp)",
                "CREATE INDEX IF NOT EXISTS idx_activity_user_id ON activity_logs(user_id)",
            ])
            
            for query in optimization_queries:
                try:
                    cursor.execute(query)
                    self.aws_conn.commit()
                    print(f"✅ Executed: {query.split()[2]} {query.split()[5]}")
                except Error as e:
                    if "already exists" in str(e):
                        continue
                    else:
                        print(f"⚠️  Warning: {e}")
            
            # Analyze tables for optimization
            for table in tables:
                try:
                    cursor.execute(f"ANALYZE TABLE {table}")
                    print(f"✅ Analyzed table: {table}")
                except Error as e:
                    print(f"⚠️  Warning analyzing {table}: {e}")
            
            cursor.close()
            print("✅ Database optimization completed")
            return True
            
        except Error as e:
            print(f"❌ Error optimizing database: {e}")
            return False
    
    def verify_migration(self):
        """Verify the migration was successful"""
        if not self.connect_local() or not self.connect_aws():
            return False
        
        try:
            local_cursor = self.local_conn.cursor()
            aws_cursor = self.aws_conn.cursor()
            
            print("🔍 Verifying migration...")
            
            # Get tables from both databases
            local_cursor.execute("SHOW TABLES")
            local_tables = set([table[0] for table in local_cursor.fetchall()])
            
            aws_cursor.execute("SHOW TABLES")
            aws_tables = set([table[0] for table in aws_cursor.fetchall()])
            
            # Check table count
            if local_tables != aws_tables:
                print(f"⚠️  Table mismatch: Local={len(local_tables)}, AWS={len(aws_tables)}")
                print(f"   Missing in AWS: {local_tables - aws_tables}")
                print(f"   Extra in AWS: {aws_tables - local_tables}")
            else:
                print(f"✅ All {len(local_tables)} tables migrated successfully")
            
            # Check row counts
            verification_results = []
            
            for table in local_tables.intersection(aws_tables):
                local_cursor.execute(f"SELECT COUNT(*) FROM {table}")
                local_count = local_cursor.fetchone()[0]
                
                aws_cursor.execute(f"SELECT COUNT(*) FROM {table}")
                aws_count = aws_cursor.fetchone()[0]
                
                status = "✅" if local_count == aws_count else "❌"
                verification_results.append({
                    'table': table,
                    'local_count': local_count,
                    'aws_count': aws_count,
                    'status': status
                })
                
                print(f"{status} {table}: Local={local_count}, AWS={aws_count}")
            
            # Summary
            successful = sum(1 for r in verification_results if r['status'] == '✅')
            total = len(verification_results)
            
            print(f"\n📊 Migration Verification Summary:")
            print(f"   Successful: {successful}/{total} tables")
            print(f"   Success Rate: {(successful/total)*100:.1f}%" if total > 0 else "N/A")
            
            local_cursor.close()
            aws_cursor.close()
            
            return successful == total
            
        except Error as e:
            print(f"❌ Error verifying migration: {e}")
            return False
    
    def close_connections(self):
        """Close database connections"""
        if self.local_conn:
            self.local_conn.close()
        if self.aws_conn:
            self.aws_conn.close()
        print("🔌 Database connections closed")

def main():
    print("🚀 Starting Database Migration Process")
    print("=====================================")
    
    # File paths
    local_config = "../backend/db_config.ini"
    aws_config = "../backend/db_config_production.ini"
    
    if not os.path.exists(local_config):
        print(f"❌ Local config file not found: {local_config}")
        return
    
    if not os.path.exists(aws_config):
        print(f"❌ AWS config file not found: {aws_config}")
        print("   Please run the migration script first to create this file")
        return
    
    migrator = DatabaseMigrator(local_config, aws_config)
    
    try:
        # Step 1: Export from local
        print("\n📤 Step 1: Exporting from local database")
        if not migrator.export_schema():
            print("❌ Schema export failed")
            return
        
        if not migrator.export_data():
            print("❌ Data export failed")
            return
        
        # Step 2: Import to AWS
        print("\n📥 Step 2: Importing to AWS RDS")
        if not migrator.import_schema():
            print("❌ Schema import failed")
            return
        
        if not migrator.import_data():
            print("❌ Data import failed")
            return
        
        # Step 3: Optimize database
        print("\n🔧 Step 3: Optimizing database")
        migrator.optimize_database()
        
        # Step 4: Verify migration
        print("\n🔍 Step 4: Verifying migration")
        if migrator.verify_migration():
            print("\n🎉 Migration completed successfully!")
        else:
            print("\n⚠️  Migration completed with warnings. Please review the results.")
        
    except KeyboardInterrupt:
        print("\n⚠️  Migration interrupted by user")
    except Exception as e:
        print(f"\n❌ Unexpected error: {e}")
    finally:
        migrator.close_connections()

if __name__ == "__main__":
    main()