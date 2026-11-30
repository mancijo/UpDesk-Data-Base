-- =============================================================
-- UpDesk - database schema (MySQL 8.0.16+)
-- Based on DER_UpDesk.md
-- =============================================================

CREATE DATABASE IF NOT EXISTS updesk
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE updesk;

-- -------------------------------------------------------------
-- users
-- -------------------------------------------------------------
CREATE TABLE users (
    id            INT          NOT NULL AUTO_INCREMENT,
    name          VARCHAR(100) NOT NULL,
    email         VARCHAR(255) NOT NULL,
    phone         VARCHAR(15)  NULL,
    department    VARCHAR(50)  NULL,
    role          VARCHAR(50)  NOT NULL DEFAULT 'User',
    password_hash VARCHAR(255) NULL,          -- NULL for the AI user (it can't log in)

    CONSTRAINT pk_users       PRIMARY KEY (id),
    CONSTRAINT uk_users_email UNIQUE (email),
    CONSTRAINT ck_users_role  CHECK (role IN ('User', 'Supervisor', 'L1', 'L2', 'AI'))
) ENGINE = InnoDB;

-- -------------------------------------------------------------
-- tickets
-- -------------------------------------------------------------
CREATE TABLE tickets (
    id          INT          NOT NULL AUTO_INCREMENT,
    user_id     INT          NOT NULL,        -- who opened the ticket
    support_id  INT          NULL,            -- who handles it (NULL until someone takes it)
    title       VARCHAR(255) NOT NULL,
    description TEXT         NOT NULL,
    category    VARCHAR(100) NOT NULL,
    status      VARCHAR(20)  NOT NULL DEFAULT 'Open',
    opened_at   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT pk_tickets PRIMARY KEY (id),
    CONSTRAINT fk_tickets_user
        FOREIGN KEY (user_id) REFERENCES users (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_tickets_support
        FOREIGN KEY (support_id) REFERENCES users (id)
        ON UPDATE CASCADE ON DELETE SET NULL,
    CONSTRAINT ck_tickets_status
        CHECK (status IN ('Open', 'In Progress', 'Resolved', 'Transferred', 'Scheduled'))
) ENGINE = InnoDB;

-- -------------------------------------------------------------
-- messages
-- -------------------------------------------------------------
CREATE TABLE messages (
    id        INT      NOT NULL AUTO_INCREMENT,
    ticket_id INT      NOT NULL,
    sender_id INT      NOT NULL,              -- who sent it (person or AI)
    sent_at   DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    content   TEXT     NOT NULL,

    CONSTRAINT pk_messages PRIMARY KEY (id),
    CONSTRAINT fk_messages_ticket
        FOREIGN KEY (ticket_id) REFERENCES tickets (id)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_messages_sender
        FOREIGN KEY (sender_id) REFERENCES users (id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

-- -------------------------------------------------------------
-- Seed: the AI user that makes the first contact
-- -------------------------------------------------------------
INSERT INTO users (name, email, role, password_hash)
VALUES ('UpDesk AI', 'ai@updesk.local', 'AI', NULL);
