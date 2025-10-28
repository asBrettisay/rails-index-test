class TinLookup < ApplicationRecord
  include PgSearch::Model

  validates :business_name, presence: true

  # Search scope using GIN index with full-text search
  pg_search_scope :search_with_gin,
    against: :business_name,
    using: {
      tsearch: {
        prefix: true
      }
    }

  # Search scope using GiST index with full-text search
  pg_search_scope :search_with_gist,
    against: :business_name,
    using: {
      tsearch: {
        prefix: true
      }
    }

  # Search scope using trigram index for fuzzy matching
  pg_search_scope :search_with_trigram,
    against: :business_name,
    using: {
      trigram: {
        threshold: 0.1
      }
    }

  # Basic search without pg_search (for comparison)
  scope :search_basic, ->(query) {
    where("business_name ILIKE ?", "%#{sanitize_sql_like(query)}%") if query.present?
  }
end
