class AddSearchIndexesToTinLookups < ActiveRecord::Migration[8.1]
  def up
    # Enable pg_trgm extension for trigram matching
    enable_extension 'pg_trgm'

    # Add GIN index for full-text search using to_tsvector
    execute <<-SQL
      CREATE INDEX index_tin_lookups_on_business_name_gin
      ON tin_lookups
      USING gin(to_tsvector('simple'::regconfig, COALESCE((business_name)::text, ''::text)));
    SQL

    # Add GiST index for full-text search using to_tsvector
    execute <<-SQL
      CREATE INDEX index_tin_lookups_on_business_name_gist
      ON tin_lookups
      USING gist(to_tsvector('simple'::regconfig, COALESCE((business_name)::text, ''::text)));
    SQL

    # Add trigram index for fuzzy/partial matching
    execute <<-SQL
      CREATE INDEX index_tin_lookups_on_business_name_trigram
      ON tin_lookups
      USING gin(COALESCE((business_name)::text, ''::text) gin_trgm_ops);
    SQL
  end

  def down
    execute "DROP INDEX IF EXISTS index_tin_lookups_on_business_name_gin"
    execute "DROP INDEX IF EXISTS index_tin_lookups_on_business_name_gist"
    execute "DROP INDEX IF EXISTS index_tin_lookups_on_business_name_trigram"
    disable_extension 'pg_trgm'
  end
end
