-- part 2. window 함수
-- 1) group by와의 차이 확인
----------------------------------------------
select customer_id, sum(paid_amount) as 결제총액

-- 1.1 group by로 고객별 결제총액 조회
select customer_id, sum(paid_amount) as 결제총액
from commerce.orders
group by customer_id
order by customer_id;

-- 1.2 window 함수로 고객별 결제총액 조회: partition by
select order_id, customer_id, paid_amount,
	sum(paid_amount) over (partition by customer_id) 고객총액
from commerce.orders
order by customer_id;

-- 1.3 윈도우 함수로 누적합계 조회: order by
select order_id, customer_id, paid_amount,
	sum(paid_amount) over (order by paid_amount)
from commerce.orders
order by paid_amount;
/*
 * partition이 생략되면 전체 행을 하나의 그룹으로 인식 (하나의 그룹이 집계 대상)
 * order by는 대상 컬럼을 정렬 후 누적 집계를 진행
 * 대신, partition by 없이 order by만 있을 경우 정렬 값이 같은 행을 함께 계산 후 누적 
 */

-- 1.4 윈도우 함수로 고객별 결제 금액
select order_id, customer_id, paid_amount,
	sum(paid_amount) over (
		partition by customer_id -- 고객별 그룹핑 (고객마다 별도로 계산)
		order by paid_amount -- '결제액 순' 누적합
	) as 고객총액
from commerce.orders;

select order_id, customer_id, paid_amount, order_ts,
	sum(paid_amount) over (
		partition by customer_id -- 고객별 그룹핑 (고객마다 별도로 계산)
		order by order_ts -- 주문 '시간순' 누적합
	) as 고객총액
from commerce.orders;

-- Q1: 고객별로 그룹핑 후 각 고객의 결제액 평균 조회
-- group by랑 다른 점은 모든 데이터 행이 다 나온다는 것임
select order_id, customer_id, paid_amount, order_ts,
	round(avg(paid_amount) over (
		partition by customer_id
	)) as 결제평균-- round 안에서 over 진행
from commerce.orders

----------------------------------------------
-- 2) 비율과 분모
-- 전체 주문에서 주문 상태별 비율 조회
----------------------------------------------
-- 2.1 윈도우 함수 쓰기 전 방식
-- 비율 계산: 100.0 * 각 상태 / 전체 주문 수 
select count(*) from commerce.orders -- 23493

select status,
	count(*) as 상태별_건수,
	round(100.0*count(*)/23493, 1) as 비중
from commerce.orders
group by status;

-- 2.2 윈도우 함수 활용
select status,
	count(*) as 상태별_건수,
	round(100.0*count(*) / sum(count(*)) over (), 1) as 비중
from commerce.orders
group by status
order by count(*);
-- partition의 역할: 특정 범주형 데이터 컬럼을 범주 별로 묶은 후 범주 내에서 집계 함수 진행

----------------------------------------------
-- 3) Partition by: 그룹별로 비율계산 시 분모는 partition by 안으로 넣음
-- '채널별' 주문상태 비율 조회할 경우 분모는 어떤 컬럼으로 설정해야할지 생각
----------------------------------------------
select channel, status,
	count(*) as 채널별_주문상태_건수,
	round(100.0*count(*) / sum(count(*)) over (partition by channel), 1) as 비중
from commerce.orders
group by channel, status
order by channel, status;

/*
 * 4) 순위 매기기: 채널(orders) 안에서 판매 수량 (order_items) 상위 3개 상품 조회
 */
-- 4.1 채널 별 각 상품의 주문 수량 조회
select o.channel, i.product_id,
	sum(i.quantity) as 상품별_주문수 -- 2. 상품별 주문 수량
from commerce.orders o join commerce.order_items i on i.order_id = o.order_id
where o.status = '완료'
group by o.channel, i.product_id -- 1. 채널 별 고유 상품별로 그룹핑 (채널별로 상품 수량을 계산해야되기 때문)
;

-- 4.2 위 테이블에서 채널별로 상품별 주문수량 순으로 내림차순 정렬 후 순위매기기
with t as (
	select o.channel, i.product_id,
		sum(i.quantity) as 상품별_주문수 -- 2. 상품별 주문 수량
	from commerce.orders o join commerce.order_items i on i.order_id = o.order_id
	where o.status = '완료'
	group by o.channel, i.product_id -- 1. 채널 별 고유 상품별로 그룹핑 (채널별로 상품 수량을 계산해야되기 때문)
)
select *,
	rank() over (partition by channel order by 상품별_주문수 desc) as 순위
	-- rank()는 순서를 매기는 함수라 괄호 안에 컬럼을 선택하지 않음
	-- 따라서, 무엇을 
from t ;


-- 4.3 채널 안에서 판매 수량 상위 3개 상품 추출
with t as (
	select o.channel, i.product_id,
		sum(i.quantity) as 상품별_주문수 -- 2. 상품별 주문 수량
	from commerce.orders o join commerce.order_items i on i.order_id = o.order_id
	where o.status = '완료'
	group by o.channel, i.product_id -- 1. 채널 별 고유 상품별로 그룹핑 (채널별로 상품 수량을 계산해야되기 때문)
),
t2 as (
	select *,
		rank() over (partition by channel order by 상품별_주문수 desc) as 순위
	from t
)
select channel, product_id, 상품별_주문수, 순위
from t2
where 순위 <= 3
order by channel, 순위;

/*
 * 5) LAG 전월대비: 직전 행의 값을 가져와 증감률을 구해보자
 * 상반기 월별 주문 수 증감률 계산
 * 증감률: 100 * (금월 - 전월) / 전월
 * 5.1 상반기 월별 주문 수량 집계
 */
select substr(order_ts, 1, 7) as ym,
	count(*) as 주문수량
from commerce.orders
where status = '완료'
	and order_ts >= '2026-01-01' and order_ts < '2026-07-01'
group by 1
order by 1;

-- 5.2 전월 주문 수량을 LAG()함수를 통해 가져와서 전월대비 증감률 계산
with monthly as (
	select substr(order_ts, 1, 7) as ym,
		count(*) as 주문수량
	from commerce.orders
	where status = '완료'
		and order_ts >= '2026-01-01' and order_ts < '2026-07-01'
	group by 1
)
select ym, 주문수량,
	-- 1) lag(): 직전 행의 값을 가져오는 함수로, ym순을 기준으로 이전 행의 값을 가져와서 새로운 컬럼에 넣음
	lag(주문수량) over (order by ym) as 전월수량,
	-- 2) 증감률 계산
	round(100.0*(주문수량 - (lag(주문수량) over (order by ym)))/(lag(주문수량) over (order by ym)), 1) as 증감률
from monthly
order by ym;







