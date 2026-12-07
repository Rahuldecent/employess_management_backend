set -e  # stop on first error

DB_USER=${DB_USER:-root}
DB_NAME=${DB_NAME:-employees_management}

echo "Running seeds on $DB_NAME..."

for file in db/seeds/*.sql; do
  echo "  → $file"
  psql -U "$DB_USER" -d "$DB_NAME" -f "$file"
done

echo "Seeds complete."