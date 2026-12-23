# 통계 모듈: 점수를 계산해서 숫자로 반환 (출력x)

# 1. 학생 한 명의 총점 계산
def calc_total(scores: dict) -> int:
    total = 0
    for subject in scores: #dict니까 subject는 index임
        total += scores[subject]

    return total

# 2. 학생 한 명의 성적 평균
def calc_avg(scores: dict) -> float:
    return calc_total(scores)/len(scores)


# 3. 특정 과목의 전체 학생 평균
def calc_each_avg(students: dict, subject: str) -> float:
    total = 0
    for student in students:
        total += students[student][subject]
    return total/len(students)


# 4. 평균순 내림차순 리스트 반환
def calc_ranking(students: dict) -> list[tuple[str, float]]:
    result = []
    for student in students:
        result.append((student, calc_avg(students[student])))
    return sorted(result, key=lambda x:x[1], reverse = True)


if __name__=="__main__":
    students = {
    "홍길동": {"수학": 85, "영어": 92, "과학": 78},
    "김영희": {"수학": 95, "영어": 88, "과학": 91},
    "이철수": {"수학": 70, "영어": 65, "과학": 80},
}
    print(calc_each_avg(students, "수학"))
    print(calc_ranking(students))