require 'rails_helper'

RSpec.describe "Users", type: :request do
  let(:user) { create(:user) }
  let(:other_user) { create(:user) }

  before { sign_in user, scope: :user }

  describe "GET /users/:id" do
    context "when viewing another user" do
      it "returns success and renders the show template" do
        get user_path(other_user)

        expect(response).to have_http_status(:ok)
        expect(response.body).to include(other_user.name)
      end
    end

    context "when viewing a non-existent user" do
      it "raises ActiveRecord::RecordNotFound" do
       get '/users/999999'
       expect(response).to have_http_status(:not_found)
      end
    end
  end

  describe "GET /profile" do
    it "shows the current user's profile" do
      get profile_users_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include(user.name)
    end
  end
end
