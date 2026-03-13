require 'rails_helper'

RSpec.describe "Organizations", type: :request do
  let(:organization) { create(:organization) }
  let(:user) { create(:user, :admin, organization:) }
  let(:user_without_org) { create(:user, :admin, organization: nil) }
  let(:valid_attributes) { { name: "Test Organization" } }
  let(:invalid_attributes) { { name: "" } }

  before do
    sign_in user, scope: :user
  end

  describe "GET /index" do
    it "renders the index page successfully" do
      get organizations_path
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Organizations")
    end
  end

  describe "GET /show" do
    it "renders the show page for the organization" do
      get organization_path(organization)
      expect(response).to have_http_status(:ok)
    end
  end

  describe "GET /new" do
    context "when user has no organization" do
      before do
        sign_in user_without_org, scope: :user
        get new_organization_path
      end
      it "renders the new page" do
        expect(response).to have_http_status(:ok)
      end
    end

    context "when user already has an organization" do
       before do
        sign_in user, scope: :user
        get new_organization_path
      end
      it "redirects to the user’s organization with alert" do
        expect(response).to redirect_to(organization_path(organization))
        follow_redirect!
        expect(response.body).to include("You already have an organization.")
      end
    end
  end

  describe "POST /create" do
    context "with valid parameters" do
      it "creates a new organization and redirects" do
        expect {
          post organizations_path, params: { organization: { name: "New Org" } }
        }.to change(Organization, :count).by(1)

        organization = Organization.last
        expect(organization.reload.name).to eq("New Org")
        expect(response).to redirect_to(organization_path(organization))
        follow_redirect!
        expect(response.body).to include("Organization created successfully.")
        expect(user.reload.organization).to eq(organization)
      end
    end

    context "with invalid parameters" do
      it "does not create a new organization and re-renders the form" do
        expect {
          post organizations_path, params: { organization: { name: "" } }
        }.not_to change(Organization, :count)

        expect(response).to have_http_status(:unprocessable_entity)
        expect(response.body).to include("New Organization").or include("error")
      end
    end
  end

  describe "GET /edit" do
    it "renders the edit template" do
      get edit_organization_path(organization)
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Edit Organization").or include(organization.name)
    end
  end

  describe "PATCH /update" do
    context "with valid params" do
      it "updates the organization and redirects" do
        patch organization_path(organization), params: { organization: { name: "Updated Name" } }

        expect(response).to redirect_to(organization_path(organization))
        follow_redirect!
        expect(response.body).to include("Organization updated successfully.")
        expect(organization.reload.name).to eq("Updated Name")
      end
    end

     context "with invalid parameters" do
      it "does not update the organization and re-renders the edit form" do
        original_name = organization.name
        patch organization_path(organization), params: { organization: { name: "" } }
        expect(response).to have_http_status(:unprocessable_entity)
        expect(response.body).to include("Edit Organization").or include("error)")
        expect(organization.reload.name).to eq(original_name)
      end
    end
  end
end
