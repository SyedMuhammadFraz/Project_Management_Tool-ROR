class WorkLog < ApplicationRecord
  MULTIPLIERS = { "w" => 5 * 8 * 60, "d" => 8 * 60, "h" => 60, "m" => 1 }.freeze
  belongs_to :user
  belongs_to :task

  validates :description, length: { minimum: 3 }
  validates :time_spent_human, presence: true
  validate :remaining_time_should_be_less_than_estimated_time
  validate :time_spent_format

  attr_accessor :remaining_time_human, :time_spent_human

  after_commit :update_task_remaining_time, on: [ :create, :update ]
  after_destroy :recalculate_remaining_time
  before_save :set_time_spent


  def remaining_time_should_be_less_than_estimated_time
    return if task.nil?

    new_total_spent = task.work_logs.where.not(id:).sum(:time_spent) + time_spent.to_i
    new_remaining_time = task.estimated_time.to_i - parse_time_string(remaining_time_human) - new_total_spent
    if new_remaining_time.negative?
      errors.add(:base, "Remaining time cannot exceed estimated time. Please adjust your logged time.")
    end
  end

  def recalculate_remaining_time
    if time_spent.blank? || task.remaining_time.blank?
      return
    end
    remaining = task.remaining_time + time_spent
    task.update!(remaining_time: remaining)
  end

  def update_task_remaining_time
    task.update!(remaining_time: parse_time_string(remaining_time_human))
    if saved_change_to_time_spent?
      task.with_lock do
        old_time, new_time = saved_change_to_time_spent
        task.remaining_time -= (new_time - (old_time || 0))
        task.save!
      end
    end
  end

  def time_spent_format
    return if time_spent_human.blank?

    unless time_spent_human.match?(/\A(\d+w\s*)?(\d+d\s*)?(\d+h\s*)?(\d+m\s*)?\z/)
      errors.add(:time_spent_human, "must be in format: e.g., '1w 2d 3h 30m'")
    end
  end

  def parse_time_string(input)
    return 0 if input.blank?

    input.scan(/(\d+)\s*([wdhm])/i).sum do |amount, unit|
      amount.to_i * MULTIPLIERS[unit.downcase]
    end
  end

  def set_time_spent
    self.time_spent = parse_time_string(time_spent_human)
  end

  def time_spent_human
    return @time_spent_human if defined?(@time_spent_human) && @time_spent_human.present?
    return "" if time_spent.blank?

    minutes = time_spent
    weeks, minutes = minutes.divmod(5 * 8 * 60)
    days, minutes = minutes.divmod(8 * 60)
    hours, minutes = minutes.divmod(60)

    str = ""
    str += "#{weeks}w " if weeks.positive?
    str += "#{days}d " if days.positive?
    str += "#{hours}h " if hours.positive?
    str += "#{minutes}m" if minutes.positive?
    str.strip
  end
end
