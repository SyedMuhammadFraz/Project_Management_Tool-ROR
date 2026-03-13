require 'rails_helper'

RSpec.describe "Projects", type: :request do
  let(:organization) { create(:organization) }
  let(:admin) { create(:user, :admin, organization: organization) }
  let!(:project) { create(:project, organization: organization) }

  before do
    sign_in admin, scope: :user
  end

  describe "GET /organizations/:organization_id/projects" do
    it "returns a successful response" do
      get organization_projects_path(organization)
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Projects")
    end
  end

  describe "GET /organizations/:organization_id/projects/:id" do
    it "shows the project details" do
      get organization_project_path(organization, project)
      expect(response).to have_http_status(:ok)
      expect(response.body).to include(project.name)
    end
  end

  describe "GET /organizations/:organization_id/projects/new" do
    it "renders the new project form successfully" do
      get new_organization_project_path(organization)

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("New Project").or include("Create Project")
    end
  end

  describe "POST /organizations/:organization_id/projects" do
    context "with valid parameters" do
      let(:project_params) { { project: { name: "New Project", description: "Demo project" } } }

      it "creates a new project" do
        expect {
          post organization_projects_path(organization), params: project_params
        }.to change(Project, :count).by(1)

        expect(response).to redirect_to(organization_projects_path(organization))
        follow_redirect!
        expect(response.body).to include("Project created successfully")
      end
    end

    context "with invalid parameters" do
      it "does not create a new organization and re-renders the form" do
        expect {
          post organization_projects_path(organization), params: { project: { name: "" } }
        }.not_to change(Project, :count)

        expect(response).to have_http_status(:unprocessable_entity)
        expect(response.body).to include("New Project").or include("error")
      end
    end
  end

  describe "PATCH /organizations/:organization_id/projects/:id" do
    context "with valid parameters" do
      it "updates the project and redirects" do
        patch organization_project_path(organization, project),
              params: { project: { name: "Updated Project" } }

        expect(response).to redirect_to(organization_projects_path(organization))
        follow_redirect!
        expect(response.body).to include("Project updated successfully.")
        expect(project.reload.name).to eq("Updated Project")
      end
    end

    context "with invalid parameters" do
      it "does not update the project and re-renders the edit form" do
        original_name = project.name
        patch organization_project_path(organization, project),
              params: { project: { name: "" } }
        expect(response).to have_http_status(:unprocessable_entity)
        expect(response.body).to include("Edit Project").or include("error")
        expect(project.reload.name).to eq(original_name)
      end
    end
  end

  describe "DELETE /organizations/:organization_id/projects/:id" do
    it "deletes the project" do
      expect {
        delete organization_project_path(organization, project)
      }.to change(Project, :count).by(-1)
      expect(response).to redirect_to(organization_projects_path)
    end
  end
end
