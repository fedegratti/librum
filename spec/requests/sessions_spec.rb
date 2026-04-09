require 'rails_helper'

RSpec.describe "Sessions", type: :request do
  let(:password) { "password123" }
  let(:user) { create(:user, password: password) }

  describe "POST /session" do
    it "returns a token with valid credentials" do
      post session_url, params: { email_address: user.email_address, password: password }

      expect(response).to have_http_status(:ok)
      body = JSON.parse(response.body)
      expect(body.dig("data", "token")).to be_present
    end

    it "creates a new session for the user" do
      expect {
        post session_url, params: { email_address: user.email_address, password: password }
      }.to change(user.sessions, :count).by(1)
    end

    it "returns unauthorized with invalid password" do
      post session_url, params: { email_address: user.email_address, password: "wrong" }

      expect(response).to have_http_status(:unauthorized)
    end

    it "returns unauthorized with non-existent email" do
      post session_url, params: { email_address: "nobody@example.com", password: password }

      expect(response).to have_http_status(:unauthorized)
    end
  end

  describe "DELETE /session" do
    it "destroys the current session" do
      headers = sign_in(user)

      expect {
        delete session_url, headers: headers
      }.to change(Session, :count).by(-1)

      expect(response).to have_http_status(:no_content)
    end

    it "returns unauthorized without a token" do
      delete session_url

      expect(response).to have_http_status(:unauthorized)
    end
  end
end
