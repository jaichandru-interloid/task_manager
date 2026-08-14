require_relative "errors"
require_relative "constants"

class Task
  include Comparable

  attr_reader :id, :title, :assignee, :priority, :status

  def initialize(id:, title:, assignee:, priority:)
    @id = id
    @title = title
    @assignee = assignee
    @status = "todo"

    set_priority(priority)
  end

  def advance
    current_index = STATUSES.index(@status)

    if current_index < STATUSES.length - 1
      @status = STATUSES[current_index + 1]
    else
      puts "Task ##{@id} is already done."
    end

    self
  end

  def <=>(other)
    priority_value <=> other.priority_value
  end

  def to_s
    "##{@id} [#{@priority}] #{@title} -> #{@assignee} (#{@status})"
  end

  protected

  def priority_value
    PRIORITIES[@priority]
  end

  private

  def set_priority(priority)
    unless PRIORITIES.key?(priority)
      raise InvalidPriorityError, "Invalid priority: #{priority}"
    end

    @priority = priority
  end
end