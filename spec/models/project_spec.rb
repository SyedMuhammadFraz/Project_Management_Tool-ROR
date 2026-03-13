require 'rails_helper'

RSpec.describe Project, type: :model do
  describe "associations" do
    it { should belong_to(:organization) }
    it { should have_many(:project_memberships).dependent(:destroy) }
    it { should have_many(:users).through(:project_memberships) }
    it { should have_many(:tasks).dependent(:destroy) }
  end

  describe "dependent behavior" do
    it "destroys associated project_memberships when project is destroyed" do
      project = create(:project)
      create(:project_membership, project: project)
      expect { project.destroy }.to change { ProjectMembership.count }.by(-1)
    end

    it "destroys associated tasks when project is destroyed" do
      project = create(:project)
      create(:task, project: project)
      expect { project.destroy }.to change { Task.count }.by(-1)
    end
  end

  describe "ransackable methods" do
    it "returns the correct ransackable attributes" do
      expect(Project.ransackable_attributes).to match_array(%w[name description])
    end

    it "returns the correct ransackable associations" do
      expect(Project.ransackable_associations).to match_array(%w[users])
    end
  end
end
