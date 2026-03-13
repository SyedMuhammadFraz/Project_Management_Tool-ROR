require "rails_helper"

RSpec.describe "Tasks", type: :request do
  let(:organization) { create(:organization) }
  let(:project) { create(:project, organization:) }
  let(:project_manager) { create(:user, :project_manager, organization:) }
  let(:task) { create(:task, project:) }
  let(:movable_task) { create(:task, project: project, status: :todo) }
  let(:assignee) { create(:user, :project_manager, organization: organization) }
  let(:qa_user) { create(:user, :qa, organization: organization) }

  let!(:task1) { create(:task, project:, title: "Fix bug", status: :todo) }
  let!(:task2) { create(:task, project:, title: "Add feature", status: :done) }

  before do
    sign_in project_manager, scope: :user
    project.users << assignee
    project.users << qa_user
  end

  describe "GET /organizations/:organization_id/projects/:project_id/tasks" do
    context "HTML format" do
      it "renders the index page successfully" do
        get organization_project_tasks_path(organization, project)

        expect(response).to have_http_status(:ok)
        expect(response.body).to include(project.name)
      end
    end

    context "Turbo Stream format" do
      it "renders the turbo stream response with the tasks partial" do
        get organization_project_tasks_path(organization, project),
            headers: { "ACCEPT" => "text/vnd.turbo-stream.html" }

        expect(response).to have_http_status(:ok)
        expect(response.media_type).to eq("text/vnd.turbo-stream.html")
        expect(response.body).to include("turbo-stream")
        expect(response.body).to include("tasks")
      end
    end

    context "when filtering with Ransack" do
      it "returns only matching tasks" do
        get organization_project_tasks_path(organization, project),
            params: { q: { title_cont: "Fix" } }

        expect(response).to have_http_status(:ok)
        expect(response.body).to include("Fix bug")
        expect(response.body).not_to include("Add feature")
      end
    end

    context "with pagination" do
      before { create_list(:task, 12, project:) }

      it "shows only the first page of tasks" do
        get organization_project_tasks_path(organization, project), params: { page: 1 }
        expect(response).to have_http_status(:ok)
        expect(response.body).to include("Next")
        expect(response.body).to include(project.tasks.first.title)
      end
    end
  end

  describe "GET /new" do
    it "renders the new task form successfully" do
      get new_organization_project_task_path(organization, project)
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("New Task")
    end
  end

  describe "POST /create" do
    context "with valid parameters" do
      let(:valid_params) do
        {
          task: {
            title: "Implement user dashboard",
            description: "Build the user dashboard with metrics and charts",
            status: :todo,
            due_date: Date.today + 5.days,
            estimated_time: 120,
            assignee_id: assignee.id,
            qa_id: qa_user.id
          }
        }
      end

      it "creates a new task" do
        expect {
          post organization_project_tasks_path(organization, project), params: valid_params
        }.to change(Task, :count).by(1)
        expect(response).to redirect_to(organization_project_tasks_path(organization, project))
        follow_redirect!
        expect(response.body).to include("Task created successfully")
      end
    end

    context "with invalid parameters" do
      let(:invalid_params) do
        { task: { title: "", description: "" } }
      end

      it "does not create a new task and renders :new" do
        expect {
          post organization_project_tasks_path(organization, project), params: invalid_params
        }.not_to change(Task, :count)

        expect(response).to have_http_status(:unprocessable_entity)
        expect(response.body).to include("error").or include("blank")
      end
    end
  end

  describe "PATCH /update" do
    let(:existing_task) { create(:task, project:, title: "Old title") }

    context "with valid params" do
      it "updates the task and redirects" do
        patch organization_project_task_path(organization, project, existing_task), params: { task: { title: "Updated title" } }
        expect(response).to redirect_to([organization, project, existing_task])
        follow_redirect!
        expect(response.body).to include("Task updated successfully")
        expect(existing_task.reload.title).to eq("Updated title")
      end
    end

    context "with invalid params" do
      it "renders :edit with errors" do
        patch organization_project_task_path(organization, project, existing_task), params: { task: { title: "" } }
        expect(response).to have_http_status(:unprocessable_entity)
        expect(response.body).to include("error").or include("blank")
      end
    end
  end

  describe "DELETE /destroy" do
    let!(:deletable_task) { create(:task, project:) }

    it "deletes the task and redirects" do
      expect {
        delete organization_project_task_path(organization, project, deletable_task)
      }.to change(Task, :count).by(-1)
      expect(response).to redirect_to(organization_project_tasks_path(organization, project))
      follow_redirect!
      expect(response.body).to include("Task deleted successfully")
    end
  end

  describe "PATCH /move" do
    let(:movable_task) { create(:task, project:, status: :todo) }

    it "updates the task status and returns turbo stream" do
      patch move_organization_project_task_path(organization, project, movable_task), params: { status: "done" }, as: :turbo_stream
      expect(movable_task.reload.status).to eq("done")
    end

    it "returns 422 if update fails" do
      allow_any_instance_of(Task).to receive(:update).and_return(false)
      patch move_organization_project_task_path(organization, project, movable_task), params: { status: "done" }, as: :turbo_stream
      expect(response).to have_http_status(:unprocessable_entity)
    end
  end
end
