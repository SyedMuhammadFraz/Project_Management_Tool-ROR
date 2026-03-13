module ApplicationHelper
  STATUS_CLASSES = {
    "todo"              => "bg-gray-200 text-gray-800",
    "in_progress"       => "bg-blue-100 text-blue-700",
    "ready_for_QA"      => "bg-yellow-100 text-yellow-700",
    "requested_changes" => "bg-red-200 text-red-700",
    "done"              => "bg-green-100 text-green-700",
    "technical_review"  => "bg-yellow-200 text-yellow-700",
    "QA_inprogress"     => "bg-pink-200 text-pink-700"
  }.freeze

  def status_badge_classes(status)
    STATUS_CLASSES[status] || "bg-gray-100 text-gray-600"
  end
end
