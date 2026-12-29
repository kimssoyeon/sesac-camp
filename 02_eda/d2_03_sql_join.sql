-- part 3. join
-------------------------------------------

-- 1. inner join: 주문(orders)에 고객 (customers)를 붙여보자
select * from commerce.orders;
select count(*) from commerce.orders;
select count(*) from commerce.customers;

select count(*) from commerce.orders, commerce.customers
where commerce.orders.customer_id = commerce.customers.customer_id;

select grade, count(*) 고객수
from commerce.customers
group by commerce.customers.grade order by 고객수;

select c.customer_id, c.grade, o.order_id, o.paid_amount from commerce.orders o 
	join commerce.customers c 
	on c.customer_id = o.customer_id;

select count(*) from (select c.customer_id, c.grade, o.order_id, o.paid_amount from commerce.orders o 
	join commerce.customers c 
	on c.customer_id = o.customer_id
);

-- 2. 동일한 컬럼의 합계 결과가 다른 경우
-- join 후에 특정 컬럼의 합계(sum) 결과가 join 전의 합계 결과와 다른 이유
select * from commerce.order_items;

select count(*) from commerce.orders;
select count(*) from commerce.order_items;

select count(*) from commerce.orders o join commerce.order_items i on i.order_id = o.order_id;

select sum(paid_amount) from commerce.orders ;

-- 중복값이 더해짐, 행이 늘어나니
select sum(o.paid_amount) from commerce.orders o join commerce.order_items i on i.order_id = o.order_id;

-- 결제 금액 중복 개수 확인
select o.paid_amount, count(*)
	from commerce.orders o join commerce.order_items i 
	on i.order_id = o.order_id
	group by o.paid_amount
	order by count(*) desc;

-- 3. left join: 짝이 없는 행 확인
-- 
select count(*) from commerce.orders o left join commerce.customers c on o.customer_id = c.customer_id;

-- cusotmers에서 null은 0개
select count(*) from commerce.orders o left join commerce.customers c on o.customer_id = c.customer_id
	where c.customer_id is null;

-- customers에 orders를 left join
select * from commerce.customers c left join commerce.orders o on o.customer_id = c.customer_id;

select count(*) from commerce.orders o left join commerce.customers c on c.customer_id = o.customer_id
	where c.customer_id is null;

-- 3.1 orders 기준 left join 후에 데이터 개수 확인
-- 주문 안한 고객들 없어짐
select count(*)
from commerce.orders o 
left join commerce.customers c 
on c.customer_id = o.customer_id;

-- 3.2 orders 기준으로 left join 후 customers 테이블의 고객 id의 null 수
select count(*)
from commerce.orders o
left join commerce.customers c
on c.customer_id = o.customer_id
where c.customer_id is null; -- 0개: 주문을 한 번도 안 한 고객은 해당 행이 삭제됨 (orders 기준 left join이기 때문)

-- 3.3 customers 기준 left join
select count(*)
from commerce.customers c
left join commerce.orders o 
on c.customer_id = o.customer_id
where o.customer_id is null;

-- 3.4 customers 기준으로 left join 후 orders 테이블의 고객 id의 null 수

-- 4. left join에서의 조건 적용: 주문을 한 번도 안 해본 고객 조회
select c.customer_id, c.gender, c.grade, o.order_id, o.status, o.paid_amount as 고객
from commerce.customers c 
left join commerce.orders o 
	on o.customer_id = c.customer_id
	and o.status = '완료'
	-- 모든 고객 정보 + 주문을 완료한 정보
	-- 주문 안 한 고객 -> 있음 -> order_id에 null 존재
where o.order_id is null; -- 주문을 한 번도 안 한 고객만 남음
-- 취소 및 반려 고객은 해당 테이블에 존재 x

-- null값부터 확인 가능
select c.customer_id, c.gender, c.grade, o.order_id, o.status, o.paid_amount as 고객
from commerce.customers c 
left join commerce.orders o 
	on o.customer_id = c.customer_id
	and o.status = '완료'
order by o.order_id nulls first;

select c.customer_id, c.gender, c.grade, o.order_id, o.status, o.paid_amount as 고객
from commerce.customers c 
left join commerce.orders o 
	on o.customer_id = c.customer_id
where o.status = '완료' and o.order_id is null;
-- 두 조건이 모순이어서 해당되는 행이 없음

-- 5. 테이블 3개 join: 주문서 한 개의 상품 목록 조회
select *
from commerce.orders o
join commerce.order_items i on i.order_id = o.order_id 
join commerce.products p on p.product_id = i.product_id;

-- Q2. 상품별 판매 수량 상위 ㅣ5개 상품의 id, name, 수량 조회
-- 판매 수량: order_items, products: id, name
select p.product_id, p.product_name , sum(o.quantity) as 판매수량
from commerce.order_items  o
left join commerce.products p 
on o.product_id = p.product_id 
group by p.product_id
order by 판매수량 desc limit 5;






