require 'rails_helper'

RSpec.describe Users::InvitationsController, type: :request do
  let!(:organization) { create(:organization) }
  let!(:admin_role)   { create(:role, name: "Admin") }
  let!(:member_role)  { create(:role, name: "Team Member") }
  let!(:admin)        { create(:user, organization:, role: admin_role) }
  let!(:member)       { create(:user, organization:, role: member_role) }

  describe "POST /users/invitation" do
    context "when an admin invites a new user" do
      before { sign_in admin, scope: :user }

      it "creates a new invited user with the same organization" do
        expect {
          post user_invitation_path, params: {
            user: {
              email: "newuser@example.com",
              role_id: member_role.id
            }
          }
        }.to change(User, :count).by(1)

        invited_user = User.last
        expect(invited_user.organization).to eq(admin.organization)
        expect(invited_user.role).to eq(member_role)
        expect(invited_user.invited_by).to eq(admin)
      end
    end

    context "when a non-admin user tries to invite someone" do
      before { sign_in member }

      it "does not allow invitation and redirects to root" do
        post user_invitation_path, params: {
          user: { email: "unauthorized@example.com" }
        }

        expect(response).to redirect_to(root_path)
        follow_redirect!
        expect(response.body).to include("Not authorized")
      end
    end
  end

  describe "GET /users/invitation/accept" do
    let(:invited_user) { User.invite!(email: "invited@example.com", invited_by: admin) }

    it "renders the invitation acceptance form" do
      get accept_user_invitation_path(invitation_token: invited_user.raw_invitation_token)
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Set your password")
    end
  end
end
