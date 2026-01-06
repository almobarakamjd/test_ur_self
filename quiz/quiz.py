#!/usr/bin/env python3
import os
import json
import random
import argparse
from pathlib import Path

try:
    import msvcrt
except Exception:
    msvcrt = None

QUESTIONS_PRIOR = Path('lib/quistions_with_explanations.json')
QUESTIONS_FALLBACK = Path('lib/quistions.json')


def load_questions(path: Path):
    data = json.loads(path.read_text(encoding='utf-8'))
    if not isinstance(data, list):
        raise ValueError('questions file must contain a JSON array')
    return data


def normalize(s):
    return '' if s is None else str(s).strip().lower()


def ask_question(q, qnum):
    print(f"\nالسؤال {qnum}: {q.get('question')}")
    options = q.get('options') or []
    labels = []
    if options:
        for i, opt in enumerate(options):
            label = chr(ord('A') + i)
            labels.append(label)
            print(f"  {label}. {opt}")

    # Allow single-key press on Windows (no Enter required), fallback to input()
    if msvcrt and os.name == 'nt':
        print('اضغط حرف الخيار أو رقم الخيار الآن:', end=' ', flush=True)
        ch = msvcrt.getwch()
        # echo the pressed key
        print(ch)
        user = ch
    else:
        user = input('إجابتك: ').strip()
    user_n = normalize(user)

    # Determine correct value(s)
    correct_raw = q.get('answer')
    correct_index = q.get('answer_index')
    correct_texts = []
    if correct_raw is not None:
        correct_texts.append(normalize(correct_raw))
    if correct_index is not None:
        try:
            ai = int(correct_index)
            if 0 <= ai < len(options):
                correct_texts.append(normalize(options[ai]))
        except Exception:
            pass
    # If answer is a single letter like 'A' or 'b'
    if isinstance(correct_raw, str) and len(correct_raw.strip()) == 1 and options:
        letter = correct_raw.strip().upper()
        idx = ord(letter) - ord('A')
        if 0 <= idx < len(options):
            correct_texts.append(normalize(options[idx]))

    # Compare user answer
    is_correct = False
    # if user provided a letter
    if user_n and len(user_n) == 1 and options:
        uletter = user_n.upper()
        if 'a' <= user_n <= 'z':
            idx = ord(uletter) - ord('A')
            if 0 <= idx < len(options):
                if normalize(options[idx]) in correct_texts or normalize(options[idx]) == normalize(correct_raw or ''):
                    is_correct = True
    # if user provided a number
    if not is_correct and user_n.isdigit() and options:
        idx = int(user_n) - 1
        if 0 <= idx < len(options):
            if normalize(options[idx]) in correct_texts:
                is_correct = True
    # compare text
    if not is_correct:
        if user_n in correct_texts:
            is_correct = True

    points = int(q.get('points') or 1)
    if is_correct:
        print('صحيح')
        expl = q.get('explanation_ar') or q.get('explanation') or ''
        if expl:
            print(expl)
        return points, points
    else:
        print('خطأ')
        # show correct answer(s)
        ca_display = None
        if correct_texts:
            ca_display = correct_texts[0]
        elif options and correct_index is not None:
            try:
                ca_display = options[int(correct_index)]
            except Exception:
                ca_display = None
        if ca_display:
            print(f'الإجابة الصحيحة: {ca_display}')
        expl = q.get('explanation_ar') or q.get('explanation') or ''
        if expl:
            print(expl)
        return 0, points


def main():
    parser = argparse.ArgumentParser(description='تشغيل اختبار تفاعلي (عربي)')
    parser.add_argument('--count', '-c', type=int, default=50, help='عدد الأسئلة (افتراضي 50)')
    args = parser.parse_args()

    qfile = QUESTIONS_PRIOR if QUESTIONS_PRIOR.exists() else QUESTIONS_FALLBACK
    if not qfile.exists():
        print(f'لم أجد ملف الأسئلة (توقّع {QUESTIONS_PRIOR} أو {QUESTIONS_FALLBACK})')
        return

    questions = load_questions(qfile)
    total_available = len(questions)
    n = min(args.count, total_available)
    if n < args.count:
        print(f'ملاحظة: العدد المطلوب {args.count} أكبر من الموجود، سيتم استخدام {n} سؤالاً.')

    random.shuffle(questions)
    chosen = questions[:n]

    score = 0
    max_score = 0
    for i, q in enumerate(chosen, start=1):
        pts_awarded, pts_max = ask_question(q, i)
        score += pts_awarded
        max_score += pts_max

    pct = (score / max_score * 100) if max_score else 0
    print(f"\nدرجتك: {score} / {max_score} ({pct:.1f}%)")


if __name__ == '__main__':
    main()
