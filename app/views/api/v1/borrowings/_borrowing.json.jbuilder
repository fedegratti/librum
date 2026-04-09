json.extract! borrowing, :id, :book_id, :borrowed_at, :due_date
json.book_title borrowing.book.title
json.overdue borrowing.overdue?
