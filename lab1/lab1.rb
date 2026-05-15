require_relative 'task-manager-v1'

def list_tasks(tasks_hash)
  puts "\nTasks:"
  puts "-----------------------------------"
  if tasks_hash.empty?
    puts "Tasks empty."
  else
    tasks_hash.each do |id, task|
      status = task[:completed] ? "[X]" : "[ ]"
      puts "#{id}. #{status} #{task[:title]} (#{task[:priority]}) #{task[:categories]} - #{task[:due_date]} - #{task[:estimated_hours]}h"
      puts "-----------------------------------"
    end
  end
end

def add_task(tasks_hash)
  title = input_title
  categories = input_categories
  priority = input_priority
  due_date = input_date
  estimated_hours = input_estimated_hours

  create_task_in_hash(tasks_hash, title, categories, priority, due_date, estimated_hours)
  puts "\nTask added successfully!"
end

def edit_task(tasks_hash)
  print "Enter task ID: "; id = gets.chomp.to_i
  task = tasks_hash[id]

  if task.nil?
    puts "Task ##{id} not found. Please try again."
    return
  end

  puts "You selected: #{task[:title]}"

  loop do
    puts "What do you want to edit:"
    puts "1. Title"
    puts "2. Categories"
    puts "3. Priority"
    puts "4. Due date"
    puts "5. Estimated hours"
    puts "6. Change completed status"
    puts "0. Back"

    choice = gets.chomp

    case choice
    when "1"
      update_task_field(tasks_hash, id, :title, input_title)
    when "2"
      update_task_field(tasks_hash, id, :categories, input_categories)
    when "3"
      update_task_field(tasks_hash, id, :priority, input_priority)
    when "4"
      update_task_field(tasks_hash, id, :due_date, input_date)
    when "5"
      update_task_field(tasks_hash, id, :estimated_hours, input_estimated_hours)
    when "6"
      toggle_task_completion(tasks_hash, id)
      puts "Status changed."
    when "0"
      break
    end
  end
end

def delete_task(tasks_hash)
  print "Enter task ID: "; id = gets.chomp.to_i
  task = tasks_hash[id]

  if task.nil?
    puts "Task ##{id} not found. Please try again."
    return
  end

  puts "You selected: #{task[:title]}"
  loop do
    puts "Are you sure"
    puts "1. Get rid of the little pest"
    puts "0. Spare the little one"
    choice = gets.chomp
    case choice
    when "1"
      remove_task_from_hash(tasks_hash, id)
      puts "Deleted."
      break
    when "0" then break
    end
  end
end


def input_title
  loop do
    print "Enter title: "; title_input = gets.chomp
    return title_input unless title_input.empty?
    puts "Title cannot be empty."
  end
end

def input_estimated_hours
  loop do
    print "Estimated hours (press Enter for 0): "; hours_input = gets.chomp
    return 0 if hours_input.empty?
    return hours_input.to_i if hours_input.to_i > 0
    puts "Please enter a valid number greater than 0."
  end
end

def input_categories
  puts "Add categories (press Enter on an empty line to stop):"
  categories = []
  loop do
    print "Category: "; category = gets.chomp
    break if category.empty?
    categories.push(category)
  end
  categories
end

def input_date
  loop do
    print "Enter date (YYYY-MM-DD): "; input_date = gets.chomp
    unless input_date.match?(/^\d{4}-\d{2}-\d{2}$/)
      puts "Please enter valid date format (YYYY-MM-DD)."
      next
    end
    begin
      parsed_date = Date.parse(input_date)
      if parsed_date < Date.today
        puts "Please enter a date in the future (or today)."
        next
      end
      return input_date
    rescue Date::Error, ArgumentError
      puts "That is not a real calendar date. Please try again."
    end
  end
end

def input_priority
  loop do
    print "Enter priority (Високий - 1, Середній - 2, Низький - 3): "; input_priority = gets.chomp.to_i
    return VALID_PRIORITIES[input_priority - 1] if input_priority.between?(1, 3)
    puts "Please enter a valid priority."
  end
end

tasks = load_data("tasks.json")

loop do
  puts "\n1. Add task"
  puts "2. Edit task"
  puts "3. Delete task"
  puts "4. List tasks"
  puts "5. Find task by title"
  puts "6. Find task by category"
  puts "7. Sort tasks by priority"
  puts "8. Save as (JSON)"
  puts "0. Exit"

  print "Enter choice: "; choice = gets.chomp

  case choice
  when "1"
    add_task_ui(tasks)
  when "2"
    edit_task_ui(tasks)
  when "3"
    delete_task_ui(tasks)
  when "4"
    list_tasks_ui(tasks)
  when "5"
    print "Enter title to search: "; search = gets.chomp
    result = search_title_in_hash(tasks, search)
    list_tasks_ui(result)
  when "6"
    print "Enter category: "; search = gets.chomp
    result = filter_category_in_hash(tasks, search)
    list_tasks_ui(result)
  when "7"
    result = sort_hash_by_priority(tasks)
    list_tasks_ui(result)
  when "8"
    save_data("tasks.json", tasks)
    puts "Saved to tasks.json!"
  when "0"
    break
  end
end