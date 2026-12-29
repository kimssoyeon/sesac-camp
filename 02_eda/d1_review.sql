create schema if not exists library;
set search_path to library; -- 작업할 스키마 지정


-- =====================================================
-- 1. 기존 테이블 삭제
-- =====================================================
-- 외래키 참조 관계 때문에 자식 테이블부터 삭제합니다.
-- CASCADE를 사용하면 관련 객체도 함께 삭제될 수 있으니 주의하세요.

DROP TABLE IF EXISTS loans CASCADE;
DROP TABLE IF EXISTS copies CASCADE;
DROP TABLE IF EXISTS book_authors CASCADE;
DROP TABLE IF EXISTS authors CASCADE;
DROP TABLE IF EXISTS books CASCADE;
DROP TABLE IF EXISTS members CASCADE;


-- =====================================================
-- 2. 회원 테이블 (members)
-- =====================================================

CREATE TABLE members (
    member_id SERIAL PRIMARY KEY,
    name VARCHAR(50) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    joined_on DATE NOT NULL DEFAULT CURRENT_DATE
);


-- =====================================================
-- 3. 도서 테이블 (books)
-- =====================================================

CREATE TABLE books (
    isbn CHAR(13) PRIMARY KEY,
    title VARCHAR(200) NOT NULL,
    published INTEGER,

    -- ISBN은 13자리 숫자만 허용
    CONSTRAINT chk_books_isbn
        CHECK (isbn ~ '^[0-9]{13}$'),

    -- 출판연도는 1450~2100 사이만 허용
    CONSTRAINT chk_books_published
        CHECK (published BETWEEN 1450 AND 2100)
);


-- =====================================================
-- 4. 저자 테이블 (authors)
-- =====================================================

CREATE TABLE authors (
    author_id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL
);


-- =====================================================
-- 5. 도서-저자 연결 테이블 (book_authors)
-- =====================================================

CREATE TABLE book_authors (
    isbn CHAR(13) NOT NULL,
    author_id INTEGER NOT NULL,

    -- 복합 기본키 설정
    PRIMARY KEY (isbn, author_id),

    -- 도서 테이블 참조
    CONSTRAINT fk_book_authors_books
        FOREIGN KEY (isbn)
        REFERENCES books(isbn),

    -- 저자 테이블 참조
    CONSTRAINT fk_book_authors_authors
        FOREIGN KEY (author_id)
        REFERENCES authors(author_id)
);


-- =====================================================
-- 6. 도서 실물 테이블 (copies)
-- =====================================================

CREATE TABLE copies (
    copy_id SERIAL PRIMARY KEY,
    isbn CHAR(13) NOT NULL,
    shelf VARCHAR(10) NOT NULL,

    -- 도서 테이블 참조
    CONSTRAINT fk_copies_books
        FOREIGN KEY (isbn)
        REFERENCES books(isbn)
);


-- =====================================================
-- 7. 대여 테이블 (loans)
-- =====================================================

CREATE TABLE loans (
    loan_id SERIAL PRIMARY KEY,
    member_id INTEGER NOT NULL,
    copy_id INTEGER NOT NULL,
    loaned_on DATE NOT NULL,
    due_on DATE NOT NULL,
    returned_on DATE,

    -- 회원 테이블 참조
    CONSTRAINT fk_loans_members
        FOREIGN KEY (member_id)
        REFERENCES members(member_id),

    -- 실물 도서 테이블 참조
    CONSTRAINT fk_loans_copies
        FOREIGN KEY (copy_id)
        REFERENCES copies(copy_id),

    -- 반납 예정일은 대여일 이후여야 함
    CONSTRAINT chk_loans_due_on
        CHECK (due_on > loaned_on),

    -- 반납일은 대여일 이상이어야 함
    CONSTRAINT chk_loans_returned_on
        CHECK (
            returned_on IS NULL
            OR returned_on >= loaned_on
        )
);


-- =====================================================
-- 8. 회원 샘플 데이터 (최대 10개)
-- =====================================================

INSERT INTO members (name, email, joined_on)
VALUES
('김민수', 'minsu@example.com', '2025-01-10'),
('이서연', 'seoyeon@example.com', '2025-02-15'),
('박지훈', 'jihoon@example.com', '2025-03-20'),
('최유진', 'yujin@example.com', '2025-04-05'),
('정현우', 'hyunwoo@example.com', '2025-05-12'),
('강수빈', 'subin@example.com', '2025-06-18'),
('윤도현', 'dohyun@example.com', '2025-07-22'),
('장하은', 'haeun@example.com', '2025-08-30'),
('임준호', 'junho@example.com', '2025-09-14'),
('한예린', 'yerin@example.com', '2025-10-01');


-- =====================================================
-- 9. 도서 샘플 데이터 (최대 10개)
-- =====================================================

INSERT INTO books (isbn, title, published)
VALUES
('9780131103627', 'The C Programming Language', 1988),
('9780134685991', 'Effective Java', 2017),
('9781491950357', 'Fluent Python', 2015),
('9780596007126', 'Head First Design Patterns', 2004),
('9780201633610', 'Design Patterns', 1994),
('9780132350884', 'Clean Code', 2008),
('9780134494166', 'Clean Architecture', 2017),
('9781617292231', 'Python Crash Course', 2015),
('9781492051367', 'Learning SQL', 2020),
('9781449319243', 'High Performance Python', 2012);


-- =====================================================
-- 10. 저자 샘플 데이터 (최대 10개)
-- =====================================================

INSERT INTO authors (name)
VALUES
('Brian W. Kernighan'),
('Dennis M. Ritchie'),
('Joshua Bloch'),
('Luciano Ramalho'),
('Eric Freeman'),
('Elisabeth Robson'),
('Erich Gamma'),
('Robert C. Martin'),
('Eric Matthes'),
('Baron Schwartz');


-- =====================================================
-- 11. 도서-저자 연결 데이터
-- =====================================================

INSERT INTO book_authors (isbn, author_id)
VALUES
('9780131103627', 1),
('9780131103627', 2),
('9780134685991', 3),
('9781491950357', 4),
('9780596007126', 5),
('9780596007126', 6),
('9780201633610', 7),
('9780132350884', 8),
('9780134494166', 8),
('9781617292231', 9);


-- =====================================================
-- 12. 실물 도서 샘플 데이터 (최대 10개)
-- =====================================================

INSERT INTO copies (isbn, shelf)
VALUES
('9780131103627', 'A-01'),
('9780131103627', 'A-02'),
('9780134685991', 'A-03'),
('9781491950357', 'B-01'),
('9781491950357', 'B-02'),
('9780596007126', 'B-03'),
('9780201633610', 'C-01'),
('9780132350884', 'C-02'),
('9780134494166', 'C-03'),
('9781617292231', 'D-01');


-- =====================================================
-- 13. 대여 샘플 데이터 (최대 10개)
-- =====================================================

INSERT INTO loans (
    member_id,
    copy_id,
    loaned_on,
    due_on,
    returned_on
)
VALUES
(1, 1, '2026-12-01', '2026-12-15', '2026-12-10'),
(2, 2, '2026-12-02', '2026-12-16', '2026-12-14'),
(3, 3, '2026-12-03', '2026-12-17', NULL),
(4, 4, '2026-12-04', '2026-12-18', NULL),
(5, 5, '2026-12-05', '2026-12-19', '2026-12-15'),
(6, 6, '2026-12-06', '2026-12-20', NULL),
(7, 7, '2026-12-07', '2026-12-21', '2026-12-18'),
(8, 8, '2026-12-08', '2026-12-22', NULL),
(9, 9, '2026-12-09', '2026-12-23', NULL),
(10, 10, '2026-12-10', '2026-12-24', NULL);


-- =====================================================
-- 14. 테이블별 데이터 확인
-- =====================================================

SELECT * FROM members;
SELECT * FROM books;
SELECT * FROM authors;
SELECT * FROM book_authors;
SELECT * FROM copies;
SELECT * FROM loans;