require 'date'
require_relative 'task-manager-v2'

class App
  VALID_PRIORITIES = ["Високий", "Середній", "Низький"]

  def initialize
    @manager = TaskManager.new
    load_data
  end

  def load_data
    if @manager.load_from_yaml('tasks.yml')
      puts "Loaded from YAML automatically."
    elsif @manager.load_from_json('tasks.json')
      puts "Loaded from JSON automatically."
    else
      puts "Creating a new database."
    end
  end

  def run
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

      print "Enter choice: "
      choice = gets.chomp

      case choice
      when "1" then add_task
      when "2" then edit_task
      when "3" then delete_task
      when "4" then list_tasks(@manager.all_tasks)
      when "5" then find_by_title
      when "6" then filter_by_category
      when "7" then sort_by_priority
      when "8"
        @manager.save_to_json("tasks.json")
        puts "Saved to tasks.json!"
      when "0"
        break
      end
    end
  ensure
    @manager.save_to_yaml('tasks.yml')
    @manager.save_to_json('tasks.yml')
    puts "Auto-saved on exit."
  end

  private

  def list_tasks(tasks_array)
    puts "\nTasks:"
    puts "-----------------------------------"
    if tasks_array.empty?
      puts "Tasks empty."
    else
      tasks_array.each do |task|
        status = task.completed ? "[X]" : "[ ]"
        puts "#{task.id}. #{status} #{task.title} (#{task.priority}) #{task.categories.join(', ')} - #{task.due_date} - #{task.estimated_hours}h"
        puts "-----------------------------------"
      end
    end
  end

  def add_task
    task = Task.new(input_title, input_categories, input_priority, input_date, input_estimated_hours)
    @manager.add_task(task)
    puts "\nTask added successfully!"
  end

  def edit_task
    print "Enter task ID: "; id = gets.chomp.to_i
    task = @manager.get_task(id)

    if task.nil?
      puts "Task ##{id} not found. Please try again."
      return
    end

    puts "You selected: #{task.title}"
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
      when "1" then task.title = input_title
      when "2" then task.categories.concat(input_categories)
      when "3" then task.priority = input_priority
      when "4" then task.due_date = input_date
      when "5" then task.estimated_hours = input_estimated_hours
      when "6" then task.completed = !task.completed
      when "0" then break
      end
    end
  end

  def delete_task
    print "Enter task ID: "; id = gets.chomp.to_i
    task = @manager.get_task(id)

    if task.nil?
      puts "Task ##{id} not found. Please try again."
      return
    end

    puts "You selected: #{task.title}"
    loop do
      puts "Are you sure"
      puts "1. Get rid of the little pest"
      puts "0. Spare the little one"
      choice = gets.chomp
      case choice
      when "1"
        @manager.delete_task(id)
        puts "Task deleted."
        break
      when "0" then break
      end
    end
  end

  def find_by_title
    print "Enter title to search: "; search_input = gets.chomp
    results = @manager.find_by_title(search_input)
    list_tasks(results)
  end

  def filter_by_category
    print "Enter category: "; search_input = gets.chomp
    results = @manager.filter_by_category(search_input)
    list_tasks(results)
  end

  def sort_by_priority
    results = @manager.sort_by_priority
    list_tasks(results)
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
end

App.new.run