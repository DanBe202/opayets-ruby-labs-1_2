require_relative 'lab1'

puts '=== Ініціалізація бази даних ==='
my_tasks = {}
list_tasks(my_tasks)

puts "\n=== 1. Тестування додавання завдань (add_task) ==="
add_task(my_tasks, 'Вивчити Ruby', ['Освіта', 'Програмування'], 'Високий', '2026-06-15', 10)
add_task(my_tasks, 'Купити продукти', ['Побут'], 'Середній', '2026-06-04', 2)
add_task(my_tasks, 'Написати звіт', ['Робота'], 'Високий', '2026-06-05', 5)

list_tasks(my_tasks)

puts "\n=== 2. Тестування редагування (edit_task) ==="
edit_task(my_tasks, 1, { completed: true, estimated_hours: 8 })
list_tasks(my_tasks)

puts "\n=== 3. Тестування пошуку та фільтрації ==="
puts "--- Пошук за словом 'звіт':"
search_results = find_by_title(my_tasks, 'звіт')
list_tasks(search_results)

puts "--- Фільтрація за категорією 'Освіта':"
category_results = filter_by_category(my_tasks, 'Освіта')
list_tasks(category_results)

puts "--- Фільтрація за пріоритетом 'Високий':"
priority_results = filter_by_priority(my_tasks, 'Високий')
list_tasks(priority_results)

puts "\n=== 4. Тестування збереження та завантаження (JSON) ==="
save_to_json(my_tasks, 'test_tasks.json')
puts 'Дані збережено у test_tasks.json'

loaded_tasks = load_from_json('test_tasks.json')
puts "\nЗавантажені дані з файлу JSON:"
list_tasks(loaded_tasks)

puts "\n=== 4. Тестування збереження та завантаження (YAML) ==="
save_to_json(my_tasks, 'test_tasks.yaml')
puts 'Дані збережено у test_tasks.yaml'

puts "\n=== 5. Тестування видалення (delete_task) ==="
delete_task(my_tasks, 2)
list_tasks(my_tasks)
