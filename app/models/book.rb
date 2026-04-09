class Book < ApplicationRecord
  validates :title, presence: true
  validates :author, presence: true
  validates :genre, presence: true
  validates :isbn, presence: true, uniqueness: true
  validates :total_copies, numericality: { only_integer: true, greater_than_or_equal_to: 0 }

  scope :search, ->(query) {
    where("title LIKE :q OR author LIKE :q OR genre LIKE :q", q: "%#{sanitize_sql_like(query)}%")
  }
end
