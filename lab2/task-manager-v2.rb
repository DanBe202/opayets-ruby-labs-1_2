require 'json'
require 'yaml'
require_relative 'task'

class TaskManager
  VALID_PRIORITIES = ["Високий", "Середній", "Низький"]

  attr_reader :collection

  def initialize
    @collection = {}
    @next_id = (@collection.keys.max || 0) + 1
  end

  def add_task(task)
    task.id = @next_id
    @collection[@next_id] = task
    @next_id += 1
  end

  def get_task(id)
    @collection[id]
  end

  def delete_task(id)
    @collection.delete(id)
  end

  def all_tasks
    @collection.values
  end

  def find_by_title(search_input)
    @collection.values.select { |task| task.title.downcase.include?(search_input.downcase) }
  end

  def filter_by_category(search_input)
    @collection.values.select do |task|
      task.categories.map(&:downcase).include?(search_input.downcase)
    end
  end

  def sort_by_priority
    @collection.values.sort_by do |task|
      VALID_PRIORITIES.index(task.priority) || 99
    end
  end

  def save_to_json(filename)
    hash_collection = @collection.transform_values(&:to_h)
    File.write(filename, JSON.pretty_generate(hash_collection))
  end

  def load_from_json(filename)
    return false unless File.exist?(filename)

    raw_data = JSON.parse(File.read(filename), symbolize_names: true)

    @collection = {}
    raw_data.each do |key, val|
      task = Task.from_h(val)
      id = key.to_s.to_i
      task.id = id
      @collection[id] = task
    end
    @next_id = (@collection.keys.max || 0) + 1
    true
  rescue JSON::ParserError => e
    puts "Error parsing JSON file: #{e.message}"
    false
  end

  def save_to_yaml(filename)
    File.write(filename, @collection.to_yaml)
  end

  def load_from_yaml(filename)
    return false unless File.exist?(filename)

    data = YAML.load_file(filename, permitted_classes: [Task, Symbol, Date])
    if data.is_a?(Hash)
      @collection = data
      @next_id = (@collection.keys.max || 0) + 1
      return true
    end
    false
  rescue StandardError => e
    puts "Error parsing YAML file: #{e.message}"
    false
  end

end