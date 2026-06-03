require 'json'
require 'yaml'
require 'date'

def add_task(collection, title, categories, priority, due_date, estimated_hours)
  next_id = (collection.keys.max || 0) + 1

  collection[next_id] = {
    title: title,
    categories: categories,
    priority: priority,
    due_date: due_date,
    estimated_hours: estimated_hours,
    completed: false
  }

  next_id
end

def edit_task(collection, id, new_data)
  unless collection.key?(id)
    puts "Error: Task #{id} not found."
    return false
  end

  collection[id].merge!(new_data)
  true
end

def delete_task(collection, id)
  unless collection.key?(id)
    puts "Error: Task #{id} not found."
    return false
  end

  collection.delete(id)
  true
end

def list_tasks(collection)
  if collection.empty?
    puts 'Collection empty.'
    return
  end

  puts "\nTask list:"
  puts '-' * 40
  collection.each do |id, task|
    status = task[:completed] ? '[X]' : '[ ]'
    puts "ID: #{id} | #{status} #{task[:title]}"
    puts "  Priority: #{task[:priority]} | Due date: #{task[:due_date]} | Hours: #{task[:estimated_hours]}h"
    puts "  category: #{task[:categories].join(', ')}"
    puts '-' * 40
  end
end

def find_by_title(collection, query)
  collection.select do |_, task|
    task[:title].downcase.include?(query.downcase)
  end
end

def filter_by_category(collection, category_query)
  collection.select do |_, task|
    task[:categories].map(&:downcase).include?(category_query.downcase)
  end
end

def filter_by_priority(collection, priority_level)
  collection.select do |_, task|
    task[:priority].downcase == priority_level.downcase
  end
end

def save_to_json(collection, filename)
  File.write(filename, JSON.pretty_generate(collection))
  true
end

def load_from_json(filename)
  raw_data = JSON.parse(File.read(filename), symbolize_names: true)
  raw_data.transform_keys { |key| key.to_s.to_i }
rescue Errno::ENOENT
  puts "Error: #{filename} not found."
  {}
rescue JSON::ParserError
  puts "Error parsing JSON file #{filename}."
  {}
end

def save_to_yaml(collection, filename)
  File.write(filename, YAML.dump(collection))
  true
end

def load_from_yaml(filename)
  raw_data = YAML.load_file(filename, symbolize_names: true) || {}
  raw_data.transform_keys { |key| key.to_s.to_i }
rescue Errno::ENOENT
  puts "Error: Файл #{filename} not found."
  {}
rescue Psych::SyntaxError
  puts "Error parsing YAML file #{filename}."
  {}
end
