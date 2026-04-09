# Librum — Thought Process & Key Decisions

## 1. API-Only Rails Application

I chose to generate a Rails API-only app from the start. This strips out unnecessary middleware like sessions, cookies, flash messages, and the entire view layer (helpers, assets, layouts). The result is a leaner, faster application without the overhead of a full-stack Rails app.

## 2. Planning Before Coding: Domain Model & User Stories

Before writing any code, I defined the domain model and wrote out the user stories. This gave me a clear picture of the entities involved (Users, Books, Borrowings, Sessions), their relationships, and the business rules (e.g., a member can't borrow the same book twice, copies must be available, due dates are 14 days out). Having that blueprint upfront made implementation more focused and reduced the need for mid-course corrections.

## 3. Test-Driven Development Throughout

I followed TDD from commit one. Every feature started with a failing test, then the minimal code to make it pass, then refactoring. This approach gave me constant feedback on the correctness of the system and made it safe to evolve the codebase without fear of breaking existing behavior. Tests served as both documentation and guardrails.

## 4. Unit and Request Tests

I wrote two layers of tests:

- **Model (unit) tests** — validations, associations, scopes, and business logic on `User`, `Book`, and `Borrowing`.
- **Request (integration) tests** — full HTTP round-trips to verify routes, authentication, authorization, response structure, and status codes.

This combination ensures that both the isolated domain logic and the full request lifecycle are covered.

## 5. Rails 8 Built-In Authentication

Instead of reaching for Devise, I used the authentication system built into Rails 8. The project needed a small but robust authentication mechanism — just sign up, log in, and log out — and Devise's extensive feature set would have been overkill. Rails 8's built-in authentication provided exactly what I needed with less complexity and no extra dependencies.

## 6. Adapting Rails 8 Authentication for API-Only Apps

Rails 8 authentication is designed with session-cookie-based apps in mind. Since this is an API-only app, I adapted it to work with token-based authentication via the `Authorization` header. The key changes were:

- **Token lookup instead of cookies**: the `find_session_by_token` method extracts the Bearer token from the `Authorization` header and looks up the session by token.
- **JSON error responses**: `request_authentication` renders a JSON `{ error: "Unauthorized" }` with a `401` status instead of redirecting to a login page.
- **Session tokens on the model**: each `Session` record stores a token that gets returned to the client on login and used for subsequent authenticated requests.

This kept the simplicity of Rails' built-in system while making it fully compatible with API clients.

## 7. Pundit for Authorization

I used Pundit to handle authorization. Pundit keeps authorization logic explicit, testable, and out of the controllers.

## 8. Jbuilder for Response Rendering

I used Jbuilder to define JSON responses as view templates. This separates the serialization concern from the controllers and makes it easy to shape the JSON output.

## 9. Postman Collection

I created a Postman collection (`docs/librum_api.postman_collection.json`) that covers all API endpoints. This serves as both a manual testing tool during development and living API documentation that can be shared with anyone who needs to interact with the system.
