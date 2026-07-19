import csv
import json

csv_file = '中国文化1000问-053fb67825.csv'

questions = []
seen_ids = set()

with open(csv_file, 'r', encoding='utf-8-sig') as f:
    reader = csv.reader(f)
    next(reader)  # Skip header
    
    for row in reader:
        if len(row) < 8:
            continue
            
        question_id = row[0]
        if question_id in seen_ids:
            continue
        seen_ids.add(question_id)
        
        question = {
            'id': question_id,
            'content': row[1],
            'answer': row[2],
            'options': row[3],
            'type': row[4],
            'difficulty': row[5],
            'category': row[6],
            'explanation': row[7],
        }
        questions.append(question)

print(f'Total unique questions: {len(questions)}')

categories = {}
for q in questions:
    cat = q['category']
    if cat not in categories:
        categories[cat] = []
    categories[cat].append(q)

print(f'Categories: {list(categories.keys())}')

with open('culture_1000/lib/data/questions.json', 'w', encoding='utf-8') as f:
    json.dump(questions, f, ensure_ascii=False, indent=2)

print('JSON file created successfully!')