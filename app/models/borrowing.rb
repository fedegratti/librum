class Borrowing < ApplicationRecord
  belongs_to :user
  belongs_to :book

  validates :borrowed_at, presence: true
  validate :not_already_borrowed_by_user, on: :create
  validate :copies_available, on: :create

  scope :active, -> { where(returned_at: nil) }
  scope :overdue, -> { active.where("borrowed_at <= ?", 14.days.ago) }

  def due_date
    borrowed_at + 14.days
  end

  def returned?
    returned_at.present?
  end

  def overdue?
    !returned? && due_date < Time.current
  end

  private

  def not_already_borrowed_by_user
    return unless user && book

    if self.class.active.exists?(user: user, book: book)
      errors.add(:book_id, "has already been borrowed by this user")
    end
  end

  def copies_available
    return unless book

    active_count = self.class.active.where(book: book).count
    if active_count >= book.total_copies
      errors.add(:base, "no copies available")
    end
  end
end
