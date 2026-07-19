#!/usr/bin/env python3
"""Convert CSV question data to JSON files for the Flutter app."""

import csv
import json
import os
import sys

CSV_PATH = os.path.join(os.path.dirname(__file__), '中国文化1000问-053fb67825.csv')
OUTPUT_DIR = os.path.join(os.path.dirname(__file__), 'culture_1000', 'lib', 'data')


def main():
    with open(CSV_PATH, 'r', encoding='utf-8-sig') as f:
        reader = csv.DictReader(f)
        rows = list(reader)

    # Group questions by category
    questions_by_category = {}
    all_questions = []

    for row in rows:
        question = {
            'id': row['题目编号'].strip(),
            'content': row['题目内容'].strip(),
            'answer': row['答案'].strip(),
            'options': row['选项'].strip(),
            'type': row['题目类型'].strip(),
            'difficulty': row['难度等级'].strip(),
            'category': row['知识领域'].strip(),
            'explanation': row['答案解析'].strip(),
        }

        category = question['category']
        if category not in questions_by_category:
            questions_by_category[category] = []
        questions_by_category[category].append(question)
        all_questions.append(question)

    os.makedirs(OUTPUT_DIR, exist_ok=True)

    # Write per-category JSON files
    for category, questions in questions_by_category.items():
        filename = os.path.join(OUTPUT_DIR, f'{category}.json')
        with open(filename, 'w', encoding='utf-8') as f:
            json.dump(questions, f, ensure_ascii=False)
        print(f'✓ {category}: {len(questions)} questions → {filename}')

    # Write combined questions.json
    combined_path = os.path.join(OUTPUT_DIR, 'questions.json')
    with open(combined_path, 'w', encoding='utf-8') as f:
        json.dump(all_questions, f, ensure_ascii=False)
    print(f'✓ ALL: {len(all_questions)} questions → {combined_path}')

    # Verify uniqueness
    ids = [q['id'] for q in all_questions]
    unique_ids = set(ids)
    if len(ids) == len(unique_ids):
        print('\n✅ All questions have unique IDs!')
    else:
        duplicates = len(ids) - len(unique_ids)
        print(f'\n❌ Found {duplicates} duplicate IDs!')

    # Summary
    print('\n--- Category Summary ---')
    for category in sorted(questions_by_category.keys()):
        qs = questions_by_category[category]
        ids_sample = [q['id'] for q in qs[:2]]
        ids_end = [q['id'] for q in qs[-2:]]
        print(f'  {category}: {len(qs)} questions ({ids_sample[0]} ... {ids_end[-1]})')


if __name__ == '__main__':
    main()
