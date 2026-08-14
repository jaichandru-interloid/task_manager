module Auditable
  LOG_FILE = "actions.log"

  def add_task(*args, **kwargs)
    task = super

    log("Task added: '#{task.title}'")

    task
  end

  def advance_task(*args)
    result = super

    if result
      log("Task advanced")
    end

    result
  end

  private

  def log(message)
    line = "[LOG] #{message}"

    puts line

    File.open(LOG_FILE, "a") do |file|
      file.puts line
    end
  end
end