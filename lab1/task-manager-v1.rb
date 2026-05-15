require 'json'
require 'date'

VALID_PRIORITIES = ["Високий", "Середній", "Низький"]

def load_data(filename)
  return {} unless File.exist?(filename)

  raw_data = JSON.parse(File.read(filename), symbolize_names: true)
  raw_data.transform_keys { |key| key.to_s.to_i }
rescue JSON::ParserError
  {}
end

def save_data(filename, tasks_hash)
  File.write(filename, JSON.pretty_generate(tasks_hash))
end

def create_task_in_hash(tasks_hash, title, categories, priority, due_date, estimated_hours)
  next_id = (tasks_hash.keys.max || 0) + 1
  tasks_hash[next_id] = {
    title: title,
    categories: categories,
    priority: priority,
    due_date: due_date,
    estimated_hours: estimated_hours,
    completed: false
  }
  next_id
end

def update_task_field(tasks_hash, id, field, value)
  return false unless tasks_hash[id]

  if field == :categories
    tasks_hash[id][:categories].concat(value)
  else
    tasks_hash[id][field] = value
  end
  true
end

def toggle_task_completion(tasks_hash, id)
  return false unless tasks_hash[id]
  tasks_hash[id][:completed] = !tasks_hash[id][:completed]
  true
end

def remove_task_from_hash(tasks_hash, id)
  tasks_hash.delete(id)
end

def search_title_in_hash(tasks_hash, search_term)
  tasks_hash.select { |_, task| task[:title].downcase.include?(search_term.downcase) }
end

def filter_category_in_hash(tasks_hash, search_term)
  tasks_hash.select do |_, task|
    task[:categories].map(&:downcase).include?(search_term.downcase)
  end
end

def sort_hash_by_priority(tasks_hash)
  sorted_array = tasks_hash.sort_by do |_, task|
    VALID_PRIORITIES.index(task[:priority]) || 99
  end
  sorted_array.to_h
end