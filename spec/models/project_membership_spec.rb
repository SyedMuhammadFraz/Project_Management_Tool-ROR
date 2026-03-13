require 'rails_helper'

RSpec.describe ProjectMembership, type: :model do
  describe "associations" do
    it { should belong_to(:project) }
    it { should belong_to(:user) }
  end

  describe "callbacks" do
    it "enqueues ProjectMemberAddedJob after create" do
      project = create(:project)
      user = create(:user)
      ActiveJob::Base.queue_adapter = :test
      expect {
        create(:project_membership, user: user, project: project)
      }.to have_enqueued_job(ProjectMemberAddedJob).with(user.id, project.id)
    end
  end

  it "does not enqueue job before save" do
    project = build(:project)
    user = build(:user)

    expect {
      ProjectMembership.new(user: user, project: project)
    }.not_to have_enqueued_job(ProjectMemberAddedJob)
  end
end
