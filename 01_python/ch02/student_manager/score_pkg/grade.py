# 판정 모듈: 계산된 숫자를 보고 등급, 보충 과목을 판단

# 1. 학생 한 명의 평균 점수를 기준으로 등급 판정
def get_grade(avg: float) -> str:
    if avg >= 90:
        return "A"
    elif avg >= 80:
        return "B"
    elif avg >= 70:
        return "C"
    elif avg >= 60:
        return "D"
    else:
        return "F"


# 2. 기준 점수 미만인 과목을 리스트로 반환
def find_weak_subjects(scores: dict, standard: int = 80) -> list[str]:
    weak = []
    for subject in scores:
        if standard > scores[subject]:
            weak.append(subject)
    return weak

if __name__=="__main__":
    pass