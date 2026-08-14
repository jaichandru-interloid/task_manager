require_relative "task_board"

board = Interloid::TaskBoard.new

loop do
  puts
  puts "===== Team Task Manager ====="
  puts "1. Add Task"
  puts "2. Move Task Forward"
  puts "3. Filter Tasks"
  puts "4. Summary"
  puts "5. Show Log"
  puts "6. Exit"
  print "Choose: "

  choice = gets.chomp

  case choice
  when "1"
    print "Title: "
    title = gets.chomp

    print "Assign to: "
    assignee = gets.chomp

    print "Priority (high/medium/low): "
    priority = gets.chomp.downcase

    begin
      task = board.add_task(
        title: title,
        assignee: assignee,
        priority: priority
      )

      puts "Task ##{task.id} created."
    rescue InvalidPriorityError => e
      puts "Error: #{e.message}"
    end

  when "2"
    print "Task ID: "
    id = gets.chomp.to_i

    if board.advance_task(id)
      puts "Task advanced."
    else
      puts "Task not found."
    end

  when "3"
    print "Filter by (member/priority/status): "
    filter = gets.chomp.downcase

    print "Value: "
    value = gets.chomp

    tasks =
      case filter
      when "member"
        board.filter_by_assignee(value)
      when "priority"
        board.filter_by_priority(value.downcase)
      when "status"
        board.filter_by_status(value.downcase)
      else
        puts "Invalid filter. Choose member, priority, or status."
        nil
      end

    if tasks
      if tasks.empty?
        puts "No matching tasks."
      else
        tasks.each do |task|
          puts task
        end
      end
    end

  when "4"
    puts
    puts "===== Summary ====="

    summary = board.summary_by_person

    if summary.empty?
      puts "No tasks yet."
    else
      summary.each do |person, data|
        puts "#{person} : #{data[:total]} tasks (#{data[:done]} done)"
      end
    end

    puts
    puts "By status:"

    counts = board.count_by_status

    puts "  todo  : #{counts["todo"]}"
    puts "  doing : #{counts["doing"]}"
    puts "  done  : #{counts["done"]}"

  when "5"
    puts
    puts "===== Action Log ====="

    if File.exist?(Auditable::LOG_FILE)
      puts File.read(Auditable::LOG_FILE)
    else
      puts "No actions logged yet."
    end

  when "6"
    puts "Goodbye!"
    break

  else
    puts "Please choose a number from 1 to 6."
  end
end