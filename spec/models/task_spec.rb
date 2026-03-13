require 'rails_helper'

RSpec.describe Task, type: :model do
  describe "associations" do
    it { should belong_to(:project) }
    it { should belong_to(:assignee).class_name("User").optional }
    it { should belong_to(:qa).class_name("User").optional }
    it { should belong_to(:parent_task).class_name("Task").optional }

    it { should have_many(:subtasks).class_name("Task").with_foreign_key("parent_task_id").dependent(:destroy) }
    it { should have_many(:comments).dependent(:destroy) }
    it { should have_many(:work_logs).dependent(:destroy) }
  end

  describe "validations" do
    subject { build(:task) }

    it { should validate_presence_of(:title) }
    it { should validate_length_of(:title).is_at_least(3).is_at_most(100) }
    it { should validate_presence_of(:description) }
    it { should validate_length_of(:description).is_at_least(10).is_at_most(500) }
    it { should validate_presence_of(:status) }
    it { should validate_presence_of(:project_id) }
    it { should validate_presence_of(:assignee_id) }
    it { should validate_presence_of(:qa_id) }
    it { should validate_presence_of(:due_date) }
    it { should validate_numericality_of(:estimated_time).only_integer.is_greater_than_or_equal_to(0) }
  end

  describe "custom validations" do
    let(:organization) { create(:organization) }
    let(:project) { create(:project, organization: organization) }
    let(:qa_role) { create(:role, :qa_role) }
    let(:team_role) { create(:role, :project_manager_role) }

    let(:qa_user) { create(:user, role: qa_role, organization: organization) }
    let(:non_qa_user) { create(:user, role: team_role, organization: organization) }

    before do
      project.users << qa_user
      project.users << non_qa_user
    end
    it "adds error if qa does not have QA role" do
      task = build(:task, project: project, qa: non_qa_user)
      task.valid?
      expect(task.errors[:qa_id]).to include("must have QA role")
    end

    it "adds error if qa does not belong to the project" do
      task = build(:task, project: project, qa: qa_user)
      allow(project.users).to receive(:where).and_return(User.none)
      task.valid?
      expect(task.errors[:qa_id]).to include("must belong to the project")
    end

    it "prevents marking done if subtasks are not done" do
      parent = create(:task, status: :in_progress)
      create(:task, parent_task: parent, status: :todo)
      parent.status = :done
      parent.valid?
      expect(parent.errors[:status]).to include("cannot be marked as done until all subtasks are completed")
    end

    it "prevents assigning a subtask as a parent of another subtask" do
      subtask = create(:task, parent_task: create(:task))
      invalid_task = build(:task, parent_task: subtask)
      invalid_task.valid?
      expect(invalid_task.errors[:parent_task_id]).to include("cannot be a subtask")
    end
  end

  describe "callbacks" do
    before { ActiveJob::Base.queue_adapter = :test }

    let(:task) { create(:task) }

    it "sets default status to :todo on initialization" do
      t = Task.new
      expect(t.status).to eq("todo")
    end

    it "sets remaining_time before creation" do
      task = create(:task, estimated_time: 120)
      expect(task.remaining_time).to eq(120)
    end

    it "enqueues TaskAssignmentNotificationJob after create if assignments changed" do
      assignee = create(:user)
      qa = create(:user, role: create(:role, name: "QA"))
      project = create(:project)
      expect {
        create(:task, assignee: assignee, qa: qa, project: project)
      }.to have_enqueued_job(TaskAssignmentNotificationJob)
    end

    it "enqueues TaskStatusNotificationJob after status update" do
      expect {
        task.update(status: "done")
      }.to have_enqueued_job(TaskStatusNotificationJob).with(task.id, "done")
    end
  end

  describe "#require_reason_if_due_date_changed" do
    let(:task) { create(:task, due_date: Date.today, update_reason: "Initial set") }

    context "when record is new" do
      it "does not require update_reason" do
        new_task = build(:task, due_date: Date.today, update_reason: nil)
        new_task.validate
        expect(new_task.errors[:update_reason]).to be_empty
      end
    end

    context "when due_date is not changed" do
      it "does not add an error" do
        task.update_reason = nil
        task.validate
        expect(task.errors[:update_reason]).to be_empty
      end
    end

    context "when due_date is changed but update_reason is blank" do
      it "adds an error message" do
        task.due_date = "2025-12-31"
        task.update_reason = nil
        task.validate
        expect(task.errors[:update_reason]).to include("must be provided when changing the due date")
      end
    end

    context "when due_date is changed and update_reason is provided" do
      it "is valid" do
        task.due_date = Date.tomorrow
        task.update_reason = "Project timeline shifted"
        task.validate
        expect(task.errors[:update_reason]).to be_empty
      end
    end
  end

  describe "instance methods" do
    it "returns total time spent" do
      task = create(:task, estimated_time: 500)
      create(:work_log, task: task, time_spent_human: "30m")
      create(:work_log, task: task, time_spent_human: "45m")
      expect(task.total_time_spent).to eq(75)
    end
  end

  describe "ransackable methods" do
    it "returns correct ransackable attributes" do
      expect(Task.ransackable_attributes).to match_array(%w[title description assignee_id qa_id])
    end

    it "returns correct ransackable associations" do
      expect(Task.ransackable_associations).to match_array(%w[assignee qa])
    end
  end
end
