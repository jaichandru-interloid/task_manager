require "minitest/autorun"
require_relative "../task"

class TaskTest < Minitest::Test
  def test_bad_priority_raises
    assert_raises(InvalidPriorityError) do
      Task.new(
        id: 1,
        title: "Invalid task",
        assignee: "Anand",
        priority: "urgent"
      )
    end
  end

  def test_tasks_sort_by_priority
    high = Task.new(
      id: 1,
      title: "High task",
      assignee: "Anand",
      priority: "high"
    )

    low = Task.new(
      id: 2,
      title: "Low task",
      assignee: "Priya",
      priority: "low"
    )

    assert high > low
  end

  def test_done_task_does_not_advance
    task = Task.new(
      id: 1,
      title: "Complete task",
      assignee: "Anand",
      priority: "medium"
    )

    task.advance
    task.advance
    task.advance

    assert_equal "done", task.status

    task.advance

    assert_equal "done", task.status
  end
end