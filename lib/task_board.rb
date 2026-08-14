require_relative "task"
require_relative "auditable"

module Interloid
  class TaskBoard
    prepend Auditable

    def initialize
      @tasks = []
      @next_id = 1
    end

    def add_task(title:, assignee:, priority:)
      task = Task.new(
        id: @next_id,
        title: title,
        assignee: assignee,
        priority: priority
      )

      @tasks << task
      @next_id += 1

      task
    end

    def find(id)
      @tasks.find { |task| task.id == id }
    end

    def advance_task(id)
      task = find(id)

      return nil unless task

      task.advance
      true
    end

    def all_by_priority
      @tasks.sort.reverse
    end

    def filter_by_status(status)
      @tasks.select { |task| task.status == status }
    end

    def filter_by_assignee(name)
      @tasks.select { |task| task.assignee == name }
    end

    def filter_by_priority(priority)
      @tasks.select { |task| task.priority == priority }
    end

    def summary_by_person
      @tasks.group_by(&:assignee).transform_values do |tasks|
        {
          total: tasks.count,
          done: tasks.count { |task| task.status == "done" }
        }
      end
    end

    def count_by_status
      @tasks.each_with_object(Hash.new(0)) do |task, counts|
        counts[task.status] += 1
      end
    end
  end
end