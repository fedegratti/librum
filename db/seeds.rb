# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end

User.create!(name: 'Librarian', email_address: 'librarian@librum.com', role: :librarian, password: 'password', password_confirmation: 'password')
member_1 = User.create!(name: 'Member', email_address: 'member1@librum.com', password: 'password', password_confirmation: 'password')
member_2 = User.create!(name: 'Member', email_address: 'member2@librum.com', password: 'password', password_confirmation: 'password')

Book.create!(title: 'The Great Gatsby', author: 'F. Scott Fitzgerald', isbn: '9780743273565', genre: 'Fiction', total_copies: 3)
Book.create!(title: 'To Kill a Mockingbird', author: 'Harper Lee', isbn: '9780060935467', genre: 'Fiction', total_copies: 2)
Book.create!(title: '1984', author: 'George Orwell', isbn: '9780451524935', genre: 'Dystopian', total_copies: 4)
Book.create!(title: 'Pride and Prejudice', author: 'Jane Austen', isbn: '9780141439518', genre: 'Romance', total_copies: 5)

Borrowing.create!(user: member_1, book: Book.first, borrowed_at: 2.weeks.from_now)
Borrowing.create!(user: member_1, book: Book.second, borrowed_at: 2.weeks.from_now, returned_at: Time.current)
Borrowing.create!(user: member_2, book: Book.second, borrowed_at: 3.days.from_now)
Borrowing.create!(user: member_1, book: Book.third, borrowed_at: 1.week.ago)
Borrowing.create!(user: member_2, book: Book.fourth, borrowed_at: 5.days.ago)
