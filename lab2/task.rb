class Task
  attr_accessor :id, :title, :categories, :priority, :due_date, :estimated_hours, :completed

  def initialize(title, categories, priority, due_date, estimated_hours, completed = false, id = nil)
    @id = id
    @title = title
    @categories = categories
    @priority = priority
    @due_date = due_date
    @estimated_hours = estimated_hours
    @completed = completed
  end

  def to_h
    {
      id: @id,
      title: @title,
      categories: @categories,
      priority: @priority,
      due_date: @due_date,
      estimated_hours: @estimated_hours,
      completed: @completed
    }
  end

  def self.from_h(hash)
    Task.new(
      hash[:title],
      hash[:categories],
      hash[:priority],
      hash[:due_date],
      hash[:estimated_hours],
      hash[:completed],
      hash[:id] || hash[:"id"]
    )
  end
end