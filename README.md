# Librum

**Librum** is a lightweight library management system built with Ruby on Rails. It provides an intuitive way for librarians to manage books and for members to borrow and track them, with a focus on simplicity, clarity, and maintainability.

## Tech Stack

* Ruby 3.4.x
* Rails 8.1.x
* PostgreSQL
* RSpec

## Setup

```bash
# Clone the repository
git clone https://github.com/fedegratti/librum.git
cd librum

# Install dependencies
bundle install

# Setup database
./bin/rails db:create db:migrate db:seed

# Run the server
./bin/rails server
```

## Run Tests

```bash
bundle exec rspec
```

## API Endpoints Postman collection

You can import the following Postman collection to test the API endpoints:
[librum_api.postman_collection.json](docs/librum_api.postman_collection.json)

## User Stories

Check out the [User Stories](docs/user_stories.md) for a detailed breakdown of the features and functionality implemented in this project.

## Domain Model

![Domain Model](docs/domain_model.jpg)

## License

MIT
