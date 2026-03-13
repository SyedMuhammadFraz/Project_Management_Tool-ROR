class Task < ApplicationRecord
  include TimeTrackable
  belongs_to :project
  belongs_to :assignee, class_name: "User", optional: true
  belongs_to :qa, class_name: "User", optional: true

  has_one_attached :file
  belongs_to :parent_task, class_name: "Task", optional: true

  has_many :subtasks, class_name: "Task", foreign_key: :parent_task_id, dependent: :destroy
  has_many :comments, dependent: :destroy
  has_many :work_logs, dependent: :destroy
  accepts_nested_attributes_for :work_logs

  enum :status, { todo: 0, in_progress: 1, technical_review: 2, requested_changes: 3, ready_for_QA: 4, QA_inprogress: 5, done: 6 }

  time_trackable_attr :estimated_time, :remaining_time

  validates :title, presence: true, length: { in: 3..100 }
  validates :description, presence: true, length: { in: 10..500 }
  validates :status, presence: true
  validates :project_id, presence: true
  validates :assignee_id, presence: true
  validates :qa_id, presence: true
  validates :due_date, presence: true
  validate :qa_must_be_valid
  validate :cannot_mark_done_if_subtasks_pending, on: :update
  validate :parent_is_not_subtask
  validates :estimated_time, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  validate :require_reason_if_due_date_changed

  before_create :set_remaining_time
  after_create_commit :enqueue_task_assignment_notifications, if: :has_task_assignments_changed?
  after_update :enqueue_task_status_notifications, if: :saved_change_to_status?
  after_initialize :set_default_status, if: :new_record?

  def self.ransackable_attributes(auth_object = nil)
    %w[title description assignee_id qa_id]
  end

  def self.ransackable_associations(auth_object = nil)
    %w[assignee qa]
  end

  def total_time_spent
    work_logs.sum(:time_spent)
  end

  def total_time_spent_human
    self.class.format_minutes(total_time_spent)
  end


  private

  def set_remaining_time
    self.remaining_time = estimated_time if estimated_time.present?
  end

  def qa_must_be_valid
    return if qa.nil?

    unless qa.qa?
      errors.add(:qa_id, "must have QA role")
    end

    unless project.users.where(id: qa.id).exists?
      errors.add(:qa_id, "must belong to the project")
    end
  end

  def cannot_mark_done_if_subtasks_pending
    return unless status == "done" && subtasks.exists?(["status != ?", Task.statuses[:done]])

    errors.add(:status, "cannot be marked as done until all subtasks are completed")
  end

  def enqueue_task_assignment_notifications
    TaskAssignmentNotificationJob.perform_later(id)
  end

  def has_task_assignments_changed?
    saved_change_to_assignee_id? || saved_change_to_qa_id?
  end

  def enqueue_task_status_notifications
    TaskStatusNotificationJob.perform_later(id, status)
  end

  def parent_is_not_subtask
    if parent_task_id.present? && parent_task.parent_task_id.present?
      errors.add(:parent_task_id, "cannot be a subtask")
    end
  end

  def set_default_status
    self.status ||= :todo if new_record?
  end

  def require_reason_if_due_date_changed
    return if new_record?

    if will_save_change_to_due_date? && update_reason.blank?
      errors.add(:update_reason, "must be provided when changing the due date")
    end
  end
end
