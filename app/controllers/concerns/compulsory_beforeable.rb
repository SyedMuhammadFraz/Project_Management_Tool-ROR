module CompulsoryBeforeable
  extend ActiveSupport::Concern

  included do
    before_action :set_organization
    before_action :set_project
    before_action :set_task
  end
end
