import psycopg2
import os
from psycopg.rows import dict_row
from psycopg_pool import ConnectionPool
from dotenv import load_dotenv, dotenv_values

load_dotenv()
postgres_user = os.getenv("POSTGRES_USER")
postgres_password = os.getenv("POSTGRES_PASSWORD")
db = os.getenv("POSTGRES_DB")

conn = psycopg2.connect(dbname=db, user=postgres_user, password=postgres_password, host="localhost", port=5432)

try:
    cur = conn.cursor()
    cur.execute("SELECT 1")
    print("Conexão Ativa!")
except psycopg2.OperationalError as e:
    print(f"Erro na conexão: {e}")

import psycopg2

cursor = conn.cursor()

sql = '''SELECT * FROM users;'''

cursor.execute(sql)
results = cursor.fetchall()
print(results)

conn.commit()
conn.close()