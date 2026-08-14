# Project 3: Team Task Manager (Command Line)

**Level:** Advanced (the most challenging of the three)
**Time to build:** 6 hours (see breakdown below)
**Covers:** Everything from Projects 1 and 2, PLUS `Comparable`, protected methods, `prepend` with logging, `method_missing`, custom exception hierarchy, `freeze`, and a full test suite

---

## Time budget — 6 hours total

| Step | Task | Time |
|---|---|---|
| 1 | Errors + frozen constants | 0:30 |
| 2 | Task class (Comparable/protected) | 1:30 |
| 3 | Auditable module (prepend) | 1:00 |
| 4 | TaskBoard class | 1:15 |
| 5 | Menu loop | 0:45 |
| 6 | Minitest (required) | 1:00 |
| | **Total** | **6:00** |

## Rules

1. Your program must work for **any valid input**, not only the examples here.
2. Where a step names a Ruby feature (`Comparable`, protected, `prepend`, `super`, `method_missing`), your answer only counts if you actually use it.
3. Build in small steps and test each step before the next.
4. No AI. Write clean, readable code.

---

## 1. What are we building?

A task manager for a small team. Tasks have a title, an owner, a priority (high/medium/low), and a status (todo/doing/done). You can add tasks, move them along, filter them, and see a summary. Every action is written to a log file automatically.

The person can:
- Add a task and assign it to a team member
- Move a task from "todo" to "doing" to "done"
- Filter tasks by member, priority, or status
- Sort tasks by priority (high first)
- See a summary — tasks per person, how many done
- See a log of every action taken

This project uses some of Ruby's **advanced** features on purpose, so you practise the harder Week 3–4 topics in a real setting.

---

## 2. What the finished program looks like

```
===== Team Task Manager =====
1. Add Task
2. Move Task Forward
3. Filter Tasks
4. Summary
5. Show Log
6. Exit
Choose: 1

Title: Fix login bug
Assign to: Anand
Priority (high/medium/low): high

[LOG] Task added: 'Fix login bug'
Task #1 created.
```

Filtering:
```
Choose: 3
Filter by: priority
Value: high

#1 [high] Fix login bug -> Anand (todo)
#4 [high] Deploy release -> Priya (doing)
```

Summary:
```
===== Summary =====
Anand : 3 tasks (1 done)
Priya : 2 tasks (2 done)

By status:
  todo  : 2
  doing : 1
  done  : 3
```

---

## 3. Words you need to understand first

Most of this you know. Here are the genuinely new ideas.

**"Comparable"** is a module Ruby gives you. If your class includes it and you write one method called `<=>`, Ruby gives you `<`, `>`, `sort`, `max`, and `min` for free. We make tasks comparable by priority.

**"Protected method"** is a method that one object of a class can call on *another* object of the same class, but outside code cannot. It sits between public (anyone) and private (nobody outside). We use it so one task can read another task's priority.

**"Prepend"** is like `include`, but the module's methods run *before* the class's own. We use it to wrap every action with a log line without editing the action itself.

**"method_missing"** is a special method Ruby calls when you try to call a method that does not exist. We use it to allow short filter commands like `high_tasks` without writing a method for each.

---

## 4. The plan — build it in this order

### Step 1 — Custom errors and the fixed lists (30 minutes)

Make `errors.rb` — a small exception **hierarchy** (both children of `TaskError`):

```ruby
class TaskError < StandardError; end
class InvalidPriorityError < TaskError; end
class InvalidStatusError < TaskError; end
```

Make `constants.rb`. Use `freeze` so these can never be changed by accident (Week 4):

```ruby
PRIORITIES = { "high" => 3, "medium" => 2, "low" => 1 }.freeze  # numbers let us compare
STATUSES   = ["todo", "doing", "done"].freeze                    # the order tasks move through
```

### Step 2 — The Task class with Comparable (1.5 hours)

Make `task.rb`. A task compares to other tasks by priority, using a **protected** method.

```ruby
require_relative "errors"
require_relative "constants"

class Task
  include Comparable
  attr_reader :id, :title, :assignee, :priority, :status

  def initialize(id:, title:, assignee:, priority:)
    # your code here:
    # store id, title, assignee; set @status to "todo";
    # call set_priority(priority) to validate and store the priority
  end

  # Move to the next status: todo -> doing -> done. Do nothing (with a message) if already done.
  # Return self so calls can be chained.
  def advance
    # your code here:
    # find the current position in STATUSES; if not last, move to the next;
    # else print that it is already done; return self
  end

  # Compare two tasks by priority. Higher priority is "bigger".
  # This must use the PROTECTED priority_value method below.
  def <=>(other)
    # your code here: compare this priority_value with the other's priority_value
  end

  def to_s
    # your code here: aim for "#1 [high] Fix login bug -> Anand (todo)"
  end

  # PROTECTED: another Task can read this, but outside code cannot.
  # It must be protected (not private) because <=> calls it on ANOTHER object.
  protected

  def priority_value
    # your code here: return the number for this priority from PRIORITIES
  end

  private

  def set_priority(priority)
    # your code here:
    # if priority is not a key in PRIORITIES, raise InvalidPriorityError;
    # otherwise store it in @priority
  end
end
```

The comment on `priority_value` matters: `<=>` needs to read the *other* task's priority number. A private method could not be called on another object, so it must be **protected**. Be ready to explain this — it is a classic interview question.

Test: make a high task and a low task, check `high > low` is true, `[low, high].sort` puts low first, and `task.advance.status` returns the next status.

### Step 3 — The logging module with prepend (1 hour)

We want a log line every time a task is added or advanced, saved to a file, **without** cluttering the task logic. Use `prepend`. Make `auditable.rb`.

```ruby
module Auditable
  LOG_FILE = "actions.log"

  # Wraps the real add_task. Because this module is PREPENDED, this runs first,
  # then super runs the real add_task in the class.
  def add_task(*args, **kwargs)
    # your code here:
    # call super to run the real add_task and keep its return value (the task);
    # log "Task added: '<title>'"; return the task
  end

  def advance_task(*args)
    # your code here:
    # call super, keep the result; if it worked, log "Task advanced"; return the result
  end

  private

  def log(message)
    # your code here:
    # build "[LOG] <message>"; print it; also append it to LOG_FILE (open in "a" mode)
  end
end
```

The key idea is `super` inside a prepended module: the module's version runs first, logs, then calls `super` to reach the real one. You wire this up next.

### Step 4 — The TaskBoard class (1.25 hours)

Make `task_board.rb`. It holds all tasks and does filtering and summarising. It **prepends** the logging module and lives in a namespace.

```ruby
require_relative "task"
require_relative "auditable"

module Interloid
  class TaskBoard
    prepend Auditable   # the log wrapper goes IN FRONT

    def initialize
      # your code here: @tasks starts empty, @next_id starts at 1
    end

    # The REAL add_task. The prepended module wraps this.
    def add_task(title:, assignee:, priority:)
      # your code here:
      # build a Task with @next_id, push it, increase @next_id, return the task
    end

    # The REAL advance_task. Also wrapped by the module.
    def advance_task(id)
      # your code here:
      # find the task by id; if none, return nil; else advance it and return true
    end

    def find(id)
      # your code here: return the task with this id, or nil (use find)
    end

    def all_by_priority
      # your code here: all tasks, highest priority first (sort, then reverse)
    end

    def filter_by_status(status)
      # your code here: tasks with this status (use select)
    end

    def filter_by_assignee(name)
      # your code here: tasks for this person (use select)
    end

    def filter_by_priority(priority)
      # your code here: tasks with this priority (use select)
    end

    # A hash: each person => {total:, done:}
    def summary_by_person
      # your code here:
      # group_by assignee, then turn each list into {total: count, done: count of done}
    end

    def count_by_status
      # your code here:
      # use each_with_object with a Hash.new(0) to count tasks per status
    end
  end
end
```

Test the wrapper fires: create a board, `add_task(...)`, and confirm you see `[LOG] Task added: '...'` even though `add_task` has no logging code inside it. That proves `prepend` works.

### Step 5 — The main menu (45 minutes)

Make `main.rb`.

```ruby
require_relative "task_board"

board = Interloid::TaskBoard.new

loop do
  # your code here:
  # 1. print the 6-line menu, read the choice
  # 2. case:
  #    "1" -> ask title, assignee, priority; call board.add_task inside
  #           begin/rescue InvalidPriorityError; print the new task id
  #    "2" -> ask an id; call board.advance_task; report success/failure
  #    "3" -> ask "member/priority/status" and a value; call the matching
  #           filter method; print the results (or "No matching tasks")
  #    "4" -> print summary_by_person and count_by_status
  #    "5" -> print the contents of the log file (or "No actions logged yet")
  #    "6" -> print goodbye and break
  #    else -> ask for 1 to 6
end
```

Run it. Add several tasks for different people and priorities, move some to done, then try the filters and summary.

### Step 6 — Tests with Minitest (1 hour) — REQUIRED

Make `test/task_test.rb`.

```ruby
require "minitest/autorun"
require_relative "../task"

class TaskTest < Minitest::Test
  def test_bad_priority_raises
    # your code here: assert_raises(InvalidPriorityError) for priority "urgent"
  end

  def test_tasks_sort_by_priority
    # your code here: a high and a low task; assert high > low
  end

  def test_done_task_does_not_advance
    # your code here: advance a task to done, advance again, assert status is still "done"
  end
end
```

Run `ruby -Itest test/task_test.rb`. All tests must pass.

---

## 5. Extra challenges (only if you finish early — the real Week 4 challenges)

1. **method_missing for quick filters.** Add `method_missing` to `TaskBoard` so `board.high_tasks`, `board.doing_tasks`, `board.done_tasks` work automatically, by reading the word before `_tasks` and filtering on it. Add `respond_to_missing?` so the object honestly reports it can handle these. Real metaprogramming.
2. **Safe navigation.** In `advance_task`, replace the "if nil" guard with `&.` so `find(id)&.advance` quietly does nothing when the task is not found.
3. **A Reportable module with tap.** Build the summary and use `tap` to log "report generated" mid-chain without breaking the chain.

---

## 6. How you know you are done

- [ ] Adding a task prints a log line automatically (proving prepend works)
- [ ] A bad priority shows a friendly message, not a crash
- [ ] Tasks move todo -> doing -> done, and a done task will not move further
- [ ] I can filter by member, priority, and status
- [ ] Tasks sort with high priority first
- [ ] The summary shows each person's totals and the status counts
- [ ] The log file has a line for every add and advance
- [ ] My Minitest file runs and all tests pass
- [ ] I can explain WHY `priority_value` had to be protected and not private

---

## 7. Concepts this project used (your revision checklist)

- **Week 1–2:** the basics, `case`, `loop`, arrays, hashes
- **Week 3:** classes, `attr_reader`, private methods, **protected methods**, modules, namespaces, **`<=>`**, **Comparable**, `select`, `find`, `group_by`, `transform_values`, `count`, `sort`, `each_with_object`, method chaining
- **Week 4:** custom exceptions and exception hierarchy, `begin`/`rescue`, file handling (append mode), **`freeze`**, **`prepend`** with `super`, **`method_missing`** and `respond_to_missing?` (extra), **`tap`** and safe navigation `&.` (extra), Minitest testing

This project reaches for the harder Week 4 tools. Get the core done and attempt one extra challenge, and you have practised the most advanced things in the whole course.

---

## A note for all three projects

Build in small steps and test each step before the next. It is much easier to fix one broken piece than to write everything and then hunt for the bug. When something breaks, read the error message slowly — Ruby usually tells you the exact line and problem. Good luck.
