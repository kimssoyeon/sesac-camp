# 파이썬 스크립트 파일
# 1. module 실행 후 import 해보기

print("calc 모듈을 import 했습니다.")
print("모듈이 수정됐습니다.")

# 2. 변수 생성 및 import
name = "calculator"

# 3. 함수 정의 및 imoprt
def add(a, b):
    return a+b

def sub(a, b):
    return a-b

# 4. __name__확인
print(f"calc 모듈 이름: {__name__}") # 스크립트 자체를 실행시켜 출력결과 확인해보기

# 이 파일에서 ""테스트"" 하고 싶은 것은 이 조건문 안에 작성하면 된다
# 5. __name__변수 활용
if __name__ == "__main__":
    print(add(1, 2))
    print(name)