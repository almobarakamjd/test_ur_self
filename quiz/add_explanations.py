#!/usr/bin/env python3
"""
Generate Arabic explanations for each question in lib/quistions.json
and write a new file lib/quistions_with_explanations.json (and a backup).

Run locally:
python quiz/add_explanations.py
"""
import json
from pathlib import Path

SRC = Path('lib/quistions.json')
BACKUP = Path('lib/quistions_backup.json')
OUT = Path('lib/quistions_with_explanations.json')


def normalize(s):
    return '' if s is None else str(s).strip().lower()


def gen_explanation(q, correct_answer):
    cat = (q.get('category') or '').lower()
    ca = normalize(correct_answer or '')
    if 'present simple' in cat:
        if ca.endswith('s'):
            return 'لأن الفاعل مفرد غائب نضيف -s للفعل في المضارع البسيط.'
        return 'هذه هي صيغة الفعل الصحيحة في المضارع البسيط.'
    if 'past simple negative' in cat:
        return "في الجملة المنفية مع 'didn't' نستخدم مصدر الفعل بدون الإضافة، لذلك الإجابة هي المصدر."
    if 'past simple' in cat:
        return 'لأنها الصيغة الثانية للفعل (الماضي البسيط).'
    if 'used to' in cat:
        return "بعد 'used to' نستخدم مصدر الفعل بدون -ing."
    if 'future' in cat or 'going to' in cat:
        return "بعد 'be going to' نستخدم مصدر الفعل بدون -ing."
    if 'adverbs of frequency' in cat:
        return 'ظرف التكرار لا يغير شكل الفعل هنا، والإجابة هي الصيغة الصحيحة وفق القاعدة.'
    if 'prepositions' in cat:
        if ca == 'at':
            return "نستخدم 'at' للأوقات والساعة (مثلاً 'at 7:00')."
        if ca == 'in':
            return "نستخدم 'in' للأشهر والمجموعات الزمنية مثل 'in May' أو 'in the morning'."
        if ca == 'on':
            return "نستخدم 'on' لأيام الأسبوع والتواريخ (مثلاً 'on Monday')."
        return 'هذه هي حرف الجر الصحيح في هذا السياق.'
    if 'count' in cat or 'non-count' in cat:
        if ca == 'many':
            return "لأن الاسم قابل للعد (countable) نستخدم 'many'."
        if ca == 'much':
            return "لأن الاسم غير قابل للعد (uncountable) نستخدم 'much'."
    if 'some' in cat or 'any' in cat:
        if ca == 'some':
            return "نستخدم 'some' في الجمل الإيجابية عندما نريد كمية غير محددة."
        if ca == 'any':
            return "نستخدم 'any' عادةً في الأسئلة أو النفي."
    if 'pronoun' in cat or 'pronouns' in cat:
        if ca == 'something':
            return "نستخدم 'something' في الجمل الإيجابية للتعبير عن شيء غير محدد."
        if ca == 'anything':
            return "نستخدم 'anything' في الأسئلة والنفي للتعبير عن أي شيء."
    return 'الإجابة مطابقة للجواب الصحيح وفقاً لمحتوى السؤال.'


def main():
    if not SRC.exists():
        print(f'ملف المصدر غير موجود: {SRC}')
        return
    data = json.loads(SRC.read_text(encoding='utf-8'))
    if not BACKUP.exists():
        BACKUP.write_text(json.dumps(data, ensure_ascii=False, indent=2), encoding='utf-8')
        print(f'نسخة احتياطية كتبت إلى {BACKUP}')
    changed = 0
    for q in data:
        if not q.get('explanation_ar'):
            correct = q.get('answer')
            if not correct and q.get('options'):
                ai = q.get('answer_index')
                if ai is not None and 0 <= int(ai) < len(q['options']):
                    correct = q['options'][int(ai)]
            q['explanation_ar'] = gen_explanation(q, correct)
            changed += 1
    OUT.write_text(json.dumps(data, ensure_ascii=False, indent=2), encoding='utf-8')
    print(f'انتهى: أضفت {changed} شرحاً إلى {OUT} (النسخة الأصلية محفوظة في {BACKUP})')


if __name__ == '__main__':
    main()
