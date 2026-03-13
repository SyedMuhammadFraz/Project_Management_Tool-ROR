require 'rails_helper'

RSpec.describe Role, type: :model do
  describe "associations" do
    it { should have_many(:users) }
  end

  describe "validations" do
    it { should validate_presence_of(:name) }
    it { should validate_uniqueness_of(:name) }

    it "is valid with a unique name" do
      role = build(:role, name: "Admin")
      expect(role).to be_valid
    end

    it "is invalid without a name" do
      role = build(:role, name: nil)
      expect(role).not_to be_valid
      expect(role.errors[:name]).to include("can't be blank")
    end
  end

  describe ".ransackable_attributes" do
    it "returns ['name']" do
      expect(Role.ransackable_attributes).to eq(["name"])
    end
  end
end
