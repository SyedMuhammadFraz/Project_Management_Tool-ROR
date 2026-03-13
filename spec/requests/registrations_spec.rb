require "rails_helper"

RSpec.describe Users::RegistrationsController, type: :request do
  let!(:admin_role) { create(:role, name: "Admin") }

  describe "POST /users" do
    context "with valid parameters" do
      let(:valid_params) do
        {
          user: {
            email: "admin@example.com",
            password: "password123",
            password_confirmation: "password123",
            name: "Admin User"
          }
        }
      end

      it "creates a new user with Admin role" do
        expect {
          post user_registration_path, params: valid_params
        }.to change(User, :count).by(1)

        user = User.last
        expect(user.role.name).to eq("Admin")
        expect(user.organization).to be_nil
        expect(response).to redirect_to(root_path).or have_http_status(:found)
      end
    end

    context "with invalid parameters" do
      let(:invalid_params) do
        { user: { email: "", password: "", password_confirmation: "" } }
      end

      it "does not create a user and re-renders the form" do
        expect {
          post user_registration_path, params: invalid_params
        }.not_to change(User, :count)

        expect(response).to have_http_status(:unprocessable_entity)
        expect(response.body).to include("error").or include("blank")
      end
    end
  end

  describe "PATCH /users" do
    let!(:user) { create(:user, role: admin_role, password: "password123") }

    before { sign_in user }

    context "with valid parameters" do
      it "updates user details successfully" do
        patch user_registration_path, params: {
          user: {
            name: "Updated Admin",
            current_password: "password123"
          }
        }

        expect(response).to redirect_to(root_path).or have_http_status(:found)
        expect(user.reload.name).to eq("Updated Admin")
      end
    end

    context "with invalid parameters" do
      it "does not update and re-renders the edit form" do
        patch user_registration_path, params: {
          user: {
            name: "",
            current_password: "wrongpassword"
          }
        }

        expect(response).to have_http_status(:unprocessable_entity)
        expect(response.body).to include("error").or include("blank")
      end
    end
  end
end
