require 'rails_helper'

RSpec.describe Organization, type: :model do
  describe "associations" do
    it { should have_many(:users) }
    it { should have_many(:projects) }
    # it { should belong_to(:admin).class_name("User").optional }
  end
end
