require "rails_helper"

RSpec.describe "WorkLogs", type: :request do
  let(:organization) { create(:organization) }
  let(:project) { create(:project, organization:) }
  let(:user) { create(:user, organization:) }
  let(:task) { create(:task, project:) }
  let!(:work_log) { create(:work_log, task:, user:) }

  before { sign_in user, scope: :user }

  describe "GET /new" do
    it "renders the new template successfully" do
      get new_organization_project_task_work_log_path(organization, project, task)
      expect(response).to have_http_status(:ok)
    end
  end

  describe "POST /create" do
    let(:valid_params) do
      {
        work_log: {
          description: "Worked on feature X",
          time_spent_human: "1h 30m",
          date_started: Date.today,
          remaining_time_human: "30m",
          user_id: user.id
        }
      }
    end

    context "with valid params" do
      it "creates a new work log and responds successfully" do
        expect {
          post organization_project_task_work_logs_path(organization, project, task), params: valid_params
        }.to change(WorkLog, :count).by(1)

        expect(response).to redirect_to(organization_project_task_path(organization, project, task))
        follow_redirect!
        expect(response.body).to include("Work log added.")
      end
    end

    context "with invalid params" do
      let(:invalid_params) { { work_log: { description: "" } } }

      it "does not create a work log and re-renders form" do
        expect {
          post organization_project_task_work_logs_path(organization, project, task), params: invalid_params
        }.not_to change(WorkLog, :count)

        expect(response).to have_http_status(:unprocessable_entity)
      end
    end
  end

  describe "PATCH /update" do
    let(:valid_update) { { work_log: { description: "Updated log" } } }
    let(:invalid_update) { { work_log: { description: "" } } }

    context "with valid params" do
      it "updates the work log" do
        patch organization_project_task_work_log_path(organization, project, task, work_log), params: valid_update

        expect(response).to redirect_to(organization_project_task_path(organization, project, task))
        follow_redirect!
        expect(response.body).to include("Work log updated.")
        expect(work_log.reload.description).to eq("Updated log")
      end
    end

    context "with invalid params" do
      it "renders the edit form again" do
        patch organization_project_task_work_log_path(organization, project, task, work_log),
              params: invalid_update

        expect(response).to have_http_status(:unprocessable_entity)
      end
    end
  end

  describe "DELETE /destroy" do
    it "deletes the work log" do
      expect {
        delete organization_project_task_work_log_path(organization, project, task, work_log)
      }.to change(WorkLog, :count).by(-1)

      expect(response).to redirect_to(organization_project_task_path(organization, project, task))
      follow_redirect!
      expect(response.body).to include("Work log deleted.")
    end
  end
end
