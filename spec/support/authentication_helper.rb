module AuthenticationHelper
  def sign_in(user)
    session = create(:session, user: user)
    { "Authorization" => "Bearer #{session.token}" }
  end
end

RSpec.configure do |config|
  config.include AuthenticationHelper, type: :request
end
