module TimeTrackable
  extend ActiveSupport::Concern
  class_methods do
    def time_trackable_attr(*fields)
      fields.each do |field|
        define_method("#{field}_human") do
          self.class.format_minutes(send(field))
        end

        define_method("#{field}_human=") do |value|
          send("#{field}=", self.class.parse_time_string(value))
        end
      end
    end

    def parse_time_string(input)
      return 0 if input.blank?

      multipliers = { "w" => 5*8*60, "d" => 8*60, "h" => 60, "m" => 1 }

      input.scan(/(\d+)\s*([wdhm])/i).sum do |amount, unit|
        amount.to_i * multipliers[unit.downcase]
      end
    end

    def format_minutes(total_minutes)
      total_minutes ||= 0

      weeks   = total_minutes / (5*8*60)
      days    = (total_minutes % (5*8*60)) / (8*60)
      hours   = (total_minutes % (8*60)) / 60
      minutes = total_minutes % 60

      result = []
      result << "#{weeks}w" if weeks > 0
      result << "#{days}d" if days > 0
      result << "#{hours}h" if hours > 0
      result << "#{minutes}m" if minutes > 0
      result.join(" ")
    end
  end
end
