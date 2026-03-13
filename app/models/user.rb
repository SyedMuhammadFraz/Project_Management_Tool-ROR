class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :invitable, :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  belongs_to :organization, optional: true
  belongs_to :role, optional: true
  has_many :comments
  has_many :project_memberships, dependent: :destroy
  has_many :projects, through: :project_memberships
  has_one_attached :avatar
  has_many :work_logs, dependent: :destroy
  has_many :assigned_tasks, class_name: "Task", foreign_key: "assignee_id", dependent: :nullify
  has_many :qa_tasks, class_name: "Task", foreign_key: "qa_id", dependent: :nullify
  scope :invited_pending, -> { where.not(invitation_token: nil).where(invitation_accepted_at: nil) }
  validates :role_id, presence: true
  validates :organization, presence: true, unless: :admin?

  before_validation :set_default_role, on: :create

  def self.ransackable_attributes(auth_object = nil)
    %w[name email]
  end

  def self.ransackable_associations(auth_object = nil)
    %w[role organization]
  end

  def admin?
    role&.name == "Admin"
  end

  def project_manager?
    role&.name == "Project Manager"
  end

  def qa?
    role&.name == "QA"
  end

  private

  def set_default_role
    self.role ||= Role.find_by(name: "Admin")
  end
end
