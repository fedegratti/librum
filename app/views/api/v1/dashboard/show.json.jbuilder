if @librarian
  json.total_books @total_books
  json.borrowed_count @borrowed_count

  json.due_today @due_today do |borrowing|
    json.id borrowing.id
    json.book_id borrowing.book_id
    json.book_title borrowing.book.title
    json.user_name borrowing.user.name
    json.due_date borrowing.due_date
  end

  json.overdue_members @overdue_members do |user|
    json.id user.id
    json.name user.name
    json.email_address user.email_address
  end
else
  json.borrowings @borrowings do |borrowing|
    json.id borrowing.id
    json.book_id borrowing.book_id
    json.book_title borrowing.book.title
    json.borrowed_at borrowing.borrowed_at
    json.due_date borrowing.due_date
    json.overdue borrowing.overdue?
  end
end
