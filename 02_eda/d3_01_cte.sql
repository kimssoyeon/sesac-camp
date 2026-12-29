-- Part 1. CTE 
-- 1) WITH:
-- 고객별 주문 수를 먼저 만들고 그 결과를 다시 주문횟수 별 고객수를 집계해보자
-- ---------------------------------------------------------------
-- 1.1 고객별 주문 수 조회 
select customer_id, count(*) as order_cnt
from commerce.orders
group by customer_id;

-- 1.2 위에서 조회한 데이터를 하나의 임시테이블로 지정 후 다시 그룹핑
with cust_orders as (
    select customer_id, count(*) as order_cnt
    from commerce.orders
    group by customer_id
)
select order_cnt, count(*) as 고객수
from cust_orders
group by order_cnt
order by order_cnt desc;

-- ---------------------------------------------------------------
-- 2) 서브쿼리와 비교:
-- ---------------------------------------------------------------
-- 2.1 with구문과 결과는 동일
select order_cnt, count(*) as 고객수
from (
    select customer_id, count(*) as order_cnt
    from commerce.orders
    group by customer_id
)
group by order_cnt
order by order_cnt desc;

-- 2.2 중첩이 깊어지면 WITH구문을 활용 시 select만 바꾸면 중간 단계를 이름으로 확인 가능
with 주문완료t as (
    select * from commerce.orders where status='완료'
),  -- 주문완료t 기준 고객별 주문금액 합산
고객별t as (
    select customer_id, sum(paid_amount) as 고객별_주문총액
    from 주문완료t 
    group by customer_id
)
-- select * from 고객별t;
-- select * from 주문완료t;
-- 주문 완료한 고객 중 주문 금액이 총 10만원이 넘는 고객만 조회 
select * from 고객별t where 고객별_주문총액 >= 100000 order by 고객별_주문총액;

-- 2.3 깊은 서브쿼리의 경우 
select * 
from (
    select customer_id, sum(paid_amount) as 고객별_주문총액
    from (
        select * from commerce.orders where status = '완료' -- 주문완료t
    )
    group by customer_id
) -- 고객별t
where 고객별_주문총액 >= 100000
order by 고객별_주문총액; 

-- ---------------------------------------------------------------
-- 3) JOIN 전에 집계
-- 주문별 상품수 테이블과 orders를 join하여 주문 완료 기준 채널별 주문수, 결제 총액, 총 상품수 조회
-- ---------------------------------------------------------------
-- 3.1 join전 집계: order_items를 주문별로 그룹핑 
select order_id, sum(quantity) as qty
from commerce.order_items
group by order_id; 

-- 3.2 위 테이블과 orders를 join하여 주문 완료 기준 채널별 주문수, 결제 총액, 총 상품수 조회
with item_sum as (
    select order_id, sum(quantity) as qty
    from commerce.order_items
    group by order_id
)
select o.channel 채널,
    count(*) 채널별_주문수,
    sum(o.paid_amount) 결제총액,
    sum(i.qty) 상품_총수량
from commerce.orders o
join item_sum i
on i.order_id = o.order_id
where o.status = '완료'
group by o.channel; 

-- ---------------------------------------------------------------
-- 4) CTE 여러개
-- 프로모션 사용여부별 요약 조회
-- 출력컬럼: 프로모션 사용, 주문수, 주문액_평균, 주문액_중앙값
-- ---------------------------------------------------------------
-- 4.1 주문완료건 중 프로모 사용여부 & 결제금액 조회 
select paid_amount,
    (promo_id is not null) as promo_used
from commerce.orders
where status='완료';

-- 4.2 promo_done을 통해 데이터 집계
with promo_done as (
    select paid_amount,
    (promo_id is not null) as promo_used
    from commerce.orders
    where status='완료'
),
summary as (
    select promo_used,
        count(*) as 프로모사용별_주문수,
        round(avg(paid_amount)) as 주문액_평균,
        percentile_cont(0.5) within group (order by paid_amount) as 주문액_중앙값
    from promo_done
    group by promo_used 
)
-- select * from summary;
select count(*) from promo_done;










