require "rails_helper"

RSpec.describe WorkLog, type: :model do

  describe "associations" do
    it { should belong_to(:user) }
    it { should belong_to(:task) }
  end

  describe "validations" do
    it { should validate_length_of(:description).is_at_least(3) }
    it { should validate_presence_of(:time_spent_human) }

    it "is invalid if remaining time exceeds estimated time" do
      task = create(:task, estimated_time: 60)
      work_log = build(:work_log, task:, remaining_time_human: "2h")

      expect(work_log).not_to be_valid
      expect(work_log.errors[:base]).to include(
        "Remaining time cannot exceed estimated time. Please adjust your logged time."
      )
    end

     it "adds an error message when time_spent_human is empty" do
      worklog = build(:work_log, time_spent_human: "")
      worklog.validate
      expect(worklog.errors[:time_spent_human]).to include("can't be blank")
    end

    it "adds an error message when time_spent_human has an invalid format" do
      worklog = build(:work_log, time_spent_human: "2 ryrr")
      worklog.validate
      expect(worklog.errors[:time_spent_human]).to include("must be in format: e.g., '1w 2d 3h 30m'")
    end

    it "is valid when time_spent_human is blank" do
      work_log = build(:work_log, time_spent_human: nil)
      work_log.validate
      expect(work_log.errors[:time_spent_human])
    end
  end

  describe "#parse_time_string" do
    it "converts valid human time to minutes" do
      work_log = build(:work_log)
      expect(work_log.parse_time_string("1w 2d 3h 30m")).to eq((1 * 5 * 8 * 60) + (2 * 8 * 60) + (3 * 60) + 30)
    end

    it "returns 0 for blank input" do
      work_log = build(:work_log)
      expect(work_log.parse_time_string(nil)).to eq(0)
    end
  end

  describe "callbacks" do
    let(:task) { create(:task, estimated_time: 1000) }
  let(:work_log) { build(:work_log, task:, time_spent_human: "2h", remaining_time_human: "6h") }

    it "updates task remaining time after create" do
      expect { work_log.save! }.to change { task.reload.remaining_time }.from(1000).to(240)
    end

    it "recalculates remaining time after destroy" do
      work_log.save!
      expect { work_log.destroy }.to change { task.reload.remaining_time }.by(work_log.time_spent)
    end

    it "does nothing if time_spent is blank" do
      work_log = build(:work_log, task:, time_spent: nil)
      expect { work_log.recalculate_remaining_time }.not_to change { task.reload.remaining_time }
    end

    it "does nothing if task.remaining_time is blank" do
      task.update!(remaining_time: nil)
      expect { work_log.recalculate_remaining_time }.not_to raise_error
    end
  end
end
