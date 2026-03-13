RSpec.configure do |config|
  # For controller/request specs:
  config.include Devise::Test::IntegrationHelpers, type: :request
end
