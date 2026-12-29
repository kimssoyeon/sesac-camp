-- 1. select: 컬럼을 선택, from: 테이블 선택
-- 스키마가 있을 경우에 스키마부터 타고 들어가야 한다
select * from commerce.orders;

select customer_id, status, promo_id, paid_amount from commerce.orders;

-- as 별명 혹은 그냥 별명 작성
select customer_id 고객_아이디, status 주문상태, promo_id 프로모션_종류,
	paid_amount 결제금액 from commerce.orders;

select count(*) from commerce.orders;

-- 해당 컬럼에 null 값이 존재할 때 
select count(promo_id) from commerce.orders; -- null 제외

select distinct promo_id from commerce.orders o; -- 고유한 범주값 확인
select count(distinct promo_id) from commerce.orders o ; -- 서로 다른 값 수, null 값 제외

-- 2. order by: 정렬 (기본: 오름차순, 내림차순 변경시 desc 추가)
select product_name, price
from commerce.products
order by price desc;

-- order by 다음 1, 2, 3 이 순서대로 order by 실행
select product_name, price
from commerce.products
order by price, product_name ;

-- 3. where: 조건에 부합하는 행만 조회
-- 주문 상태가 '완료'이면서 결제 금액이 100000원 이상인 데이터를 내림차순 정렬하여 조회
-- 1월인 데이터만 보고싶다
select customer_id , order_ts, status, paid_amount, channel 
from commerce.orders 
where 
	status = '완료' 
	and paid_amount  >= 100000
	and order_ts >= '2026-01-01'
	and order_ts < '2026-02-01'
order by paid_amount desc;

-- 4. 집계함수: sum, avg, 중앙값, 최솟값, 최댓값
-- percentile_cont는 100퍼센트중에 (0.5는 50퍼센트에 위치해있는 값) 
select sum(paid_amount) 총합, 
	round(avg(paid_amount ), 1) 평균, 
	PERCENTILE_CONT(0.5) within group (order by paid_amount) 중앙값,
	min(paid_amount),
	max(paid_amount)
from commerce.orders 
where status = '완료'
	and order_ts >= '2026-01-01'
	and order_ts < '2026-02-01';

-- 5. group by: 그룹별 집계 쿼리 (범주형 컬럼만 그룹핑 가능)
-- 고객별로 결제금액 총합, 평균, 중앙값
select customer_id, 
	sum(paid_amount) 총합,
	round(avg(paid_amount), 1) 평균,
	PERCENTILE_CONT(0.5) within group (order by paid_amount ) 중앙값
from commerce.orders
group by customer_id
order by 총합 desc;

-- 데이터 범주 값을 모르겠을땐 찍어보기
select distinct status from commerce.orders;

select channel, status, count(*) as 주문수, round(avg(paid_amount), 1) from commerce.orders
	group by channel, status
	order by channel, 주문수 desc;

-- 6. having: group by 후 조건걸기
select promo_id, count(*) as 주문수
from commerce.orders
where order_ts >= '2026-01-01'
	and order_ts < '2026-02-01'
group by promo_id
having count(*) >= 100
order by 주문수;















