require 'rails_helper'

RSpec.describe "Api::V1::Registrations", type: :request do
  let(:valid_params) do
    {
      registration: {
        name: "Jane Doe",
        email_address: "jane@example.com",
        password: "password123",
        password_confirmation: "password123"
      }
    }
  end

  describe "POST /api/v1/registration" do
    it "creates a new user with member role" do
      expect {
        post api_v1_registration_url, params: valid_params
      }.to change(User, :count).by(1)

      expect(response).to have_http_status(:created)
      body = JSON.parse(response.body)
      expect(body["name"]).to eq("Jane Doe")
      expect(body["email_address"]).to eq("jane@example.com")
      expect(body["role"]).to eq("member")
    end

    it "returns an auth token" do
      post api_v1_registration_url, params: valid_params

      body = JSON.parse(response.body)
      expect(body["token"]).to be_present
    end

    it "creates a session for the new user" do
      expect {
        post api_v1_registration_url, params: valid_params
      }.to change(Session, :count).by(1)
    end

    it "returns unprocessable_content when name is missing" do
      post api_v1_registration_url, params: {
        registration: { email_address: "jane@example.com", password: "password123", password_confirmation: "password123" }
      }
      expect(response).to have_http_status(:unprocessable_content)
    end

    it "returns unprocessable_content when email is missing" do
      post api_v1_registration_url, params: {
        registration: { name: "Jane Doe", password: "password123", password_confirmation: "password123" }
      }
      expect(response).to have_http_status(:unprocessable_content)
    end

    it "returns unprocessable_content when password is missing" do
      post api_v1_registration_url, params: {
        registration: { name: "Jane Doe", email_address: "jane@example.com" }
      }
      expect(response).to have_http_status(:unprocessable_content)
    end

    it "returns unprocessable_content when email is already taken" do
      create(:user, email_address: "jane@example.com")

      post api_v1_registration_url, params: valid_params
      expect(response).to have_http_status(:unprocessable_content)
    end

    it "does not require authentication" do
      post api_v1_registration_url, params: valid_params
      expect(response).not_to have_http_status(:unauthorized)
    end
  end
end
