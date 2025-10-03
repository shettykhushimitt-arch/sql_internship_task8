USE library_database_management_system;

-- creating procedures without paramenters

DROP PROCEDURE IF EXISTS list_all_books;

DELIMITER $$

CREATE PROCEDURE list_all_books()
BEGIN
    SELECT * FROM book;
END$$

DELIMITER ;

SHOW PROCEDURE STATUS WHERE Db = 'library_database_management_system';



CALL list_all_books();


DROP PROCEDURE IF EXISTS list;
DELIMITER $$

CREATE PROCEDURE list()
BEGIN
    SELECT * FROM book where year > '1990';
END$$

DELIMITER ;


SHOW PROCEDURE STATUS WHERE Db = 'library_database_management_system';

CALL list();

-- procedure with in parameter
DROP PROCEDURE IF EXISTS list_books_after_year;

DELIMITER $$
CREATE PROCEDURE list_books_after_year(IN p_year INT)
BEGIN
  SELECT book_id, title, year
  FROM book
  WHERE year > p_year
  ORDER BY year;
END $$
DELIMITER ;

SHOW PROCEDURE STATUS WHERE Db = 'library_database_management_system';

CALL list_books_after_year(1995);

DROP PROCEDURE IF EXISTS add_book_checked;
DELIMITER $$
CREATE PROCEDURE add_book_checked(
  IN p_title VARCHAR(150),
  IN p_author_id INT,
  IN p_publisher VARCHAR(100),
  IN p_year INT,
  IN p_isbn VARCHAR(20),
  IN p_copies INT
)
BEGIN
  DECLARE v_cnt INT DEFAULT 0;

  -- Check that author exists
  SELECT COUNT(*) INTO v_cnt
  FROM author
  WHERE author_id = p_author_id;

  IF v_cnt = 0 THEN
    -- Raise a readable error
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Author does not exist';
  ELSE
    INSERT INTO book (title, author_id, publisher, year, isbn, copies)
    VALUES (p_title, p_author_id, p_publisher, p_year, p_isbn, p_copies);
  END IF;
END $$
DELIMITER ;

-- Example: try adding (will fail if author_id not present)
CALL add_book_checked('New Title', 2, 'MyPub', 2024, 'ISBN123', 4);

-- Check inserted rows
SELECT * FROM book WHERE title = 'New Title';

-- procedure with out parameter

DROP PROCEDURE IF EXISTS get_total_books;
DELIMITER $$
CREATE PROCEDURE get_total_books(OUT p_total INT)
BEGIN
  SELECT COUNT(*) INTO p_total FROM book;
END $$
DELIMITER ;

-- Call and capture OUT param
CALL get_total_books(@total_books);
SELECT @total_books AS total_books;

-- using inout parameter

DROP PROCEDURE IF EXISTS increase_copies_by_inout;
DELIMITER $$
CREATE PROCEDURE increase_copies_by_inout(IN p_book_id INT, INOUT p_delta INT)
BEGIN
  UPDATE book
  SET copies = copies + p_delta
  WHERE book_id = p_book_id;

  -- Return the new copies count into the INOUT variable
  SELECT copies INTO p_delta FROM book WHERE book_id = p_book_id;
END $$
DELIMITER ;

-- Usage:
SET @delta = 2;         -- how many to add
CALL increase_copies_by_inout(1, @delta);
SELECT @delta AS new_copies_for_book_1;


