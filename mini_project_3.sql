DROP DATABASE IF EXISTS db_miniproject3;
CREATE DATABASE db_miniproject3;
USE db_miniproject3;

-- REQ-07: ON DELETE CASCADE
CREATE TABLE Users (
    user_id INT PRIMARY KEY AUTO_INCREMENT,
    username VARCHAR(50) UNIQUE NOT NULL,
    password VARCHAR(255) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE Posts (
    post_id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT,
    content TEXT NOT NULL,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    -- REQ-07
    FOREIGN KEY (user_id) 
    REFERENCES Users(user_id)
    ON DELETE CASCADE
);

CREATE TABLE Comments (
    comment_id INT PRIMARY KEY AUTO_INCREMENT,
    post_id INT,
    user_id INT,
    content TEXT NOT NULL,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    
    -- REQ-07
    FOREIGN KEY (post_id) 
    REFERENCES Posts(post_id)
    ON DELETE CASCADE,
    
    -- REQ-07
    FOREIGN KEY (user_id) 
    REFERENCES Users(user_id)
    ON DELETE CASCADE
);

CREATE TABLE Friends (
    user_id INT,
    friend_id INT,
    status VARCHAR(20) CHECK (status IN ('pending', 'accepted')),

    PRIMARY KEY (user_id, friend_id),

    -- REQ-07
    FOREIGN KEY (user_id) 
    REFERENCES Users(user_id)
    ON DELETE CASCADE,

    -- REQ-07
    FOREIGN KEY (friend_id) 
    REFERENCES Users(user_id)
    ON DELETE CASCADE,

    CONSTRAINT chk_not_self CHECK (user_id != friend_id)
);

CREATE TABLE Likes (
    user_id INT,
    post_id INT,

    PRIMARY KEY (user_id, post_id),

    -- REQ-07
    FOREIGN KEY (user_id) 
    REFERENCES Users(user_id)
    ON DELETE CASCADE,

    -- REQ-07
    FOREIGN KEY (post_id) 
    REFERENCES Posts(post_id)
    ON DELETE CASCADE
);

-- REQ-06: INDEX
CREATE INDEX idx_post_created_at
ON Posts(created_at);

INSERT INTO Users(username, password, email) VALUES
('hung', '123456', 'hung@gmail.com'),
('an', '123456', 'an@gmail.com'),
('minh', '123456', 'minh@gmail.com');

INSERT INTO Posts(user_id, content) VALUES
(1, 'Hello mọi người'),
(2, 'Hôm nay trời đẹp'),
(1, 'Đang học SQL');

INSERT INTO Comments(post_id, user_id, content) VALUES
(1, 2, 'Hay quá'),
(1, 3, 'Bài viết hữu ích'),
(2, 1, 'Đúng vậy');

INSERT INTO Likes(user_id, post_id) VALUES
(1, 2),
(2, 1),
(3, 1);

INSERT INTO Friends(user_id, friend_id, status) VALUES
(1, 2, 'accepted'),
(1, 3, 'pending'),
(2, 3, 'accepted');

-- REQ-01: VIEW USER INFO
CREATE VIEW vw_UserInfo AS
SELECT user_id, username, email, created_at
FROM Users;

-- REQ-02: VIEW THỐNG KÊ BÀI VIẾT
CREATE VIEW vw_PostStatistics AS (
	SELECT p.post_id, p.content, u.username, COUNT(DISTINCT l.user_id) AS total_likes, COUNT(DISTINCT c.comment_id) AS total_comments
	FROM Posts p
	JOIN Users u 
	ON p.user_id = u.user_id
	LEFT JOIN Likes l
	ON p.post_id = l.post_id
	LEFT JOIN Comments c
	ON p.post_id = c.post_id
	GROUP BY p.post_id, p.content, u.username
);

-- REQ-03: ĐĂNG KÝ USER
DELIMITER //
CREATE PROCEDURE RegisterUser(
    IN p_username VARCHAR(50),
    IN p_password VARCHAR(255),
    IN p_email VARCHAR(100)
)
BEGIN
    DECLARE email_count INT;
    SELECT COUNT(*) INTO email_count
    FROM Users
    WHERE email = p_email;
    IF email_count = 0 THEN
        INSERT INTO Users(username, password, email)
        VALUES(p_username, p_password, p_email);
    ELSE
        SELECT 'Email đã được sử dụng';
    END IF;
END 
// DELIMITER ;

-- REQ-04: ĐĂNG BÀI VIẾT
DELIMITER //
CREATE PROCEDURE CreatePost(
    IN p_user_id INT,
    IN p_content TEXT,
    OUT new_post_id INT
)
BEGIN
    INSERT INTO Posts(user_id, content)
    VALUES(p_user_id, p_content);
    SELECT MAX(post_id) INTO new_post_id
    FROM Posts;
END 
// DELIMITER ;

-- REQ-05: DANH SÁCH BẠN BÈ PHÂN TRANG
DELIMITER //
CREATE PROCEDURE GetFriendsPagination(
    IN p_user_id INT,
    IN p_limit INT,
    IN p_offset INT
)
BEGIN
    SELECT u.username, u.email FROM Friends AS f
    JOIN Users AS u
    ON f.friend_id = u.user_id
    WHERE f.user_id = p_user_id
    AND f.status = 'accepted'
    LIMIT p_limit
    OFFSET p_offset;
END 
// DELIMITER ;