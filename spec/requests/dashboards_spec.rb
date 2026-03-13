require 'rails_helper'

RSpec.describe "Dashboards", type: :request do
  describe "GET /dashboard" do
    let(:user) { create(:user) }
    let(:org) { create(:organization) }
    let(:project) { create(:project, organization: org) }

    let!(:todo_task) { create(:task, status: :todo, assignee: user, project: project) }
    let!(:in_progress_task) { create(:task, status: :in_progress, assignee: user, project: project) }
    let!(:done_task) { create(:task, status: :done, assignee: user, project: project) }

    before do
      sign_in user, scope: :user
      get dashboard_path
    end

    it "renders successfully" do
      expect(response).to have_http_status(:ok)
    end

    it "displays the user's tasks" do
      expect(response.body).to include(todo_task.title)
      expect(response.body).to include(in_progress_task.title)
      expect(response.body).to include(done_task.title)
    end

    it "does not include other users’ tasks" do
      other_task = create(:task, status: :todo)
      get dashboard_path
      expect(response.body).not_to include(other_task.title)
    end
  end
end
