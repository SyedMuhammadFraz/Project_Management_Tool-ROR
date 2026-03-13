require 'rails_helper'

RSpec.describe "Comments", type: :request do
  let(:organization) { create(:organization) }
  let(:project) { create(:project, organization:) }
  let(:task) { create(:task, project:) }
  let(:user) { create(:user, organization:) }
  let!(:comment) { create(:comment, task:, user:) }

  before do
    allow_any_instance_of(CommentPolicy).to receive_messages(create?: true, update?: true, destroy?: true, edit?: true)
    sign_in user, scope: :user
  end

  describe "POST /create" do
    context "with valid parameters" do
      let(:valid_params) { { comment: { content: "This is a test comment", user_id: user.id } } }

      it "creates a new comment" do
        expect {
          post organization_project_task_comments_path(organization, project, task), params: valid_params
        }.to change(Comment, :count).by(1)

        expect(response).to redirect_to([organization, project, task])
        follow_redirect!
        expect(response.body).to include("Comment added")
      end
    end
  end

  describe "GET /edit" do
    it "renders the edit form partial" do
      get edit_organization_project_task_comment_path(organization, project, task, comment)
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("form")
    end
  end

  describe "PATCH /update" do
    context "with valid parameters" do
      it "updates the comment and redirects" do
        patch organization_project_task_comment_path(organization, project, task, comment),
              params: { comment: { content: "Updated comment" } }

        expect(response).to redirect_to([organization, project, task])
        follow_redirect!
        expect(response.body).to include("Comment updated")
        expect(comment.reload.content).to eq("Updated comment")
      end
    end

    context "with invalid parameters" do
      it "does not update and re-renders the edit form" do
        patch organization_project_task_comment_path(organization, project, task, comment),
              params: { comment: { content: "" } }

        expect redirect_to([organization, project, task])
        expect(comment.reload.content).not_to eq("")
      end
    end
  end

  describe "DELETE /destroy" do
    context "when user owns the comment" do
      it "deletes the comment and redirects" do
        expect {
          delete organization_project_task_comment_path(organization, project, task, comment)
        }.to change(Comment, :count).by(-1)

        expect(response).to redirect_to([organization, project, task])
        follow_redirect!
        expect(response.body).to include("Comment deleted")
      end
    end

    context "when user does not own the comment" do
      let(:other_user) { create(:user, organization:) }
      let!(:foreign_comment) { create(:comment, task:, user: other_user) }

      it "does not delete the comment and redirects with alert" do
        expect {
          delete organization_project_task_comment_path(organization, project, task, foreign_comment)
        }.not_to change(Comment, :count)

        expect(response).to redirect_to([organization, project, task])
        follow_redirect!
        expect(response.body).to include("You can only delete your own comments.")
      end
    end

    it "returns a turbo_stream response (Turbo request)" do
      expect {
        delete organization_project_task_comment_path(organization, project, task, comment),
               headers: { "Accept" => "text/vnd.turbo-stream.html" }
      }.to change(Comment, :count).by(-1)

      expect(response.media_type).to eq("text/vnd.turbo-stream.html")
      expect(response.body).to include("turbo-stream")
    end
  end
end
