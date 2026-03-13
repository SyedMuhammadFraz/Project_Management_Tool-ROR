require 'rails_helper'

RSpec.describe User, type: :model do
  describe "associations" do
    it { should belong_to(:role).optional }
    it { should have_many(:comments) }
    it { should have_many(:project_memberships).dependent(:destroy) }
    it { should have_many(:projects).through(:project_memberships) }
    it { should have_many(:work_logs).dependent(:destroy) }
    it { should have_many(:assigned_tasks).class_name("Task").with_foreign_key("assignee_id").dependent(:nullify) }
    it { should have_many(:qa_tasks).class_name("Task").with_foreign_key("qa_id").dependent(:nullify) }
  end

  describe "validations" do
    it { should validate_presence_of(:role_id) }

    context "when user is not an admin" do
      it "validates presence of organization" do
        role = create(:role, name: "Developer")
        user = build(:user, role: role, organization: nil)
        expect(user).not_to be_valid
        expect(user.errors[:organization]).to include("can't be blank")
      end
    end

    context "when user is an admin" do
      it "does not require organization" do
        role = create(:role, name: "Admin")
        user = build(:user, role: role, organization: nil)
        expect(user).to be_valid
      end
    end
  end

  describe "scopes" do
    describe ".invited_pending" do
      let!(:pending_user) { create(:user, invitation_token: "abc123", invitation_accepted_at: nil) }
      let!(:accepted_user) { create(:user, invitation_token: "xyz123", invitation_accepted_at: Time.current) }
      let!(:regular_user) { create(:user, invitation_token: nil) }

      it "returns users who are invited but not yet accepted" do
        result = User.invited_pending
        expect(result).to include(pending_user)
        expect(result).not_to include(accepted_user, regular_user)
      end
    end
  end

  describe "instance methods" do
    it "returns true for admin? if role is Admin" do
      user = build(:user, :admin)
      expect(user.admin?).to be true
    end

    it "returns true for project_manager? if role is Project Manager" do
      user = build(:user, :project_manager)
      expect(user.project_manager?).to be true
    end

    it "returns true for qa? if role is QA" do
      user = build(:user, :qa)
      expect(user.qa?).to be true
    end
  end

  describe "callbacks" do
    it "sets default role to Admin before create if none given" do
      create(:role, name: "Admin")
      user = create(:user, role: nil)
      expect(user.role.name).to eq("Admin")
    end
  end

  describe ".ransackable_attributes" do
    it "returns ['name', 'email']" do
      expect(User.ransackable_attributes).to eq(%w[name email])
    end
  end

  describe ".ransackable_associations" do
    it "returns ['role', 'organization']" do
      expect(User.ransackable_associations).to eq(%w[role organization])
    end
  end
end
