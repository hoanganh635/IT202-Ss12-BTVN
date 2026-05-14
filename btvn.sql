-- Tạo database và chọn
CREATE DATABASE IF NOT EXISTS Social_Network;
USE Social_Network;

-- Bảng Users
CREATE TABLE IF NOT EXISTS Users (
    user_id VARCHAR(10) PRIMARY KEY,
    user_name VARCHAR(50) NOT NULL,
    user_password VARCHAR(255) NOT NULL,
    user_email VARCHAR(100) NOT NULL UNIQUE CHECK (user_email LIKE '%@gmail.com'),
    user_created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- Bảng Posts
CREATE TABLE IF NOT EXISTS Posts (
    post_id VARCHAR(10) PRIMARY KEY,
    user_id VARCHAR(10) NOT NULL,
    post_content TEXT NOT NULL,
    post_created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    post_is_deleted BOOLEAN NOT NULL DEFAULT FALSE,
    FOREIGN KEY (user_id) REFERENCES Users(user_id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- Bảng Likes (một user chỉ like 1 post 1 lần)
CREATE TABLE IF NOT EXISTS Likes (
    like_id VARCHAR(10) PRIMARY KEY,
    user_id VARCHAR(10) NOT NULL,
    post_id VARCHAR(10) NOT NULL,
    like_created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES Users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (post_id) REFERENCES Posts(post_id) ON DELETE CASCADE,
    UNIQUE KEY ux_user_post (user_id, post_id)
) ENGINE=InnoDB;

-- Bảng Comments
CREATE TABLE IF NOT EXISTS Comments (
    comment_id INT PRIMARY KEY AUTO_INCREMENT,
    post_id VARCHAR(10) NOT NULL,
    user_id VARCHAR(10) NOT NULL,
    comment_content TEXT NOT NULL,
    comment_created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES Users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (post_id) REFERENCES Posts(post_id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- Bảng Friends
CREATE TABLE IF NOT EXISTS Friends (
    friendship_id VARCHAR(10) PRIMARY KEY,
    send_id VARCHAR(10) NOT NULL,
    receive_id VARCHAR(10) NOT NULL,
    status ENUM('pending','accepted','blocked') NOT NULL DEFAULT 'pending',
    friend_created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (send_id) REFERENCES Users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (receive_id) REFERENCES Users(user_id) ON DELETE CASCADE,
    CHECK (send_id <> receive_id),
    UNIQUE KEY ux_send_receive (send_id, receive_id)
) ENGINE=InnoDB;

-- Index để tối ưu truy vấn theo thời gian tạo bài
CREATE INDEX IF NOT EXISTS idx_posts_created_at ON Posts(post_created_at);

-- Dữ liệu mẫu: Users
INSERT INTO Users (user_id, user_name, user_password, user_email) VALUES
('U001', 'Nguyen An',   '123456', 'an@gmail.com'),
('U002', 'Tran Binh',   '123456', 'binh@gmail.com'),
('U003', 'Le Nam',      '123456', 'nam@gmail.com');

-- Dữ liệu mẫu: Posts
INSERT INTO Posts (post_id, user_id, post_content) VALUES
('P001', 'U001', 'Hôm nay học MySQL thấy hay quá!'),
('P002', 'U002', 'Ai biết cách tối ưu query không?'),
('P003', 'U003', 'Vừa làm xong mini project Social Network.');

-- Dữ liệu mẫu: Likes
INSERT INTO Likes (like_id, user_id, post_id) VALUES
('L001', 'U002', 'P001'),
('L002', 'U003', 'P001'),
('L003', 'U001', 'P002'),
('L004', 'U003', 'P002'),
('L005', 'U001', 'P003'),
('L006', 'U002', 'P003');

-- Dữ liệu mẫu: Comments
INSERT INTO Comments (post_id, user_id, comment_content) VALUES
('P001', 'U002', 'Mình cũng đang học, hay lắm bạn ơi!'),
('P001', 'U003', 'Cố lên An!'),
('P002', 'U001', 'Bạn thử dùng INDEX xem sao.'),
('P003', 'U003', 'Cho mình xem code với!');

-- Dữ liệu mẫu: Friends
INSERT INTO Friends (friendship_id, send_id, receive_id, status) VALUES
('F001', 'U001', 'U002', 'accepted'),
('F002', 'U001', 'U003', 'accepted'),
('F003', 'U002', 'U003', 'pending');

-- VIEW: Thông tin user
CREATE OR REPLACE VIEW view_user_info AS
SELECT user_id, user_name, user_email, user_created_at
FROM Users;

-- PROCEDURE: Hiển thị thông tin user theo ID
DELIMITER //
CREATE PROCEDURE show_info_user(IN ID_USER_INPUT VARCHAR(10))
BEGIN
    SELECT * 
    FROM view_user_info
    WHERE user_id = ID_USER_INPUT;
END //
DELIMITER ;

-- Gọi ví dụ procedure
-- CALL show_info_user('U001');

-- VIEW: Thống kê bài viết (đếm chính xác số comment và số like)
CREATE OR REPLACE VIEW view_post_statistics AS
SELECT 
    p.post_id,
    p.user_id,
    p.post_content,
    COALESCE(lc.so_like, 0) AS so_like,
    COALESCE(cc.so_cmt, 0) AS so_cmt,
    p.post_created_at
FROM Posts p
LEFT JOIN (
    SELECT post_id, COUNT(*) AS so_like
    FROM Likes
    GROUP BY post_id
) lc ON p.post_id = lc.post_id
LEFT JOIN (
    SELECT post_id, COUNT(*) AS so_cmt
    FROM Comments
    GROUP BY post_id
) cc ON p.post_id = cc.post_id
ORDER BY so_cmt ASC;

-- Xem thống kê
-- SELECT * FROM view_post_statistics;
