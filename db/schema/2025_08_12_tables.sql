-- ============================================================================
-- Link Management Database - Schema Creation Script (MariaDB 10)
-- Purpose: Create core tables and history tables (users, projects, links)
--          and association table (project_links).
-- Charset/Collation: utf8mb4 / utf8mb4_unicode_ci
-- Engine: InnoDB
-- ============================================================================

-- Optional: choose your database
-- USE your_database_name;

-- Safety: ensure consistent state during creation
SET FOREIGN_KEY_CHECKS = 0;

-- ============================================================================
-- Table: users
-- Stores application users with roles.
-- ============================================================================
CREATE TABLE IF NOT EXISTS `users` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT 'Primary key: unique user identifier',
  `username` VARCHAR(100) NOT NULL COMMENT 'Unique username for login and display',
  `password_hash` VARCHAR(255) NOT NULL COMMENT 'Password hash (e.g., bcrypt/argon2)',
  `role` ENUM('user','admin') NOT NULL DEFAULT 'user' COMMENT 'Role for RBAC: user or admin',
  `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT 'Creation timestamp',
  PRIMARY KEY (`id`),
  UNIQUE KEY `ux_users_username` (`username`)
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_unicode_ci
  COMMENT='Application users with roles';

-- ============================================================================
-- Table: projects
-- Stores user-owned projects.
-- ============================================================================
CREATE TABLE IF NOT EXISTS `projects` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT 'Primary key: unique project identifier',
  `user_id` INT UNSIGNED NOT NULL COMMENT 'FK to users.id: project owner',
  `title` VARCHAR(200) NOT NULL COMMENT 'Project title',
  `description` TEXT NULL COMMENT 'Project description (optional)',
  `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT 'Creation timestamp',
  PRIMARY KEY (`id`),
  KEY `ix_projects_user_id` (`user_id`),
  CONSTRAINT `fk_projects_user`
    FOREIGN KEY (`user_id`) REFERENCES `users`(`id`)
    ON DELETE CASCADE
    ON UPDATE CASCADE
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_unicode_ci
  COMMENT='User-owned projects';

-- ============================================================================
-- Table: links
-- Stores unique internet links independent of projects.
-- Note: url is VARCHAR(2048) to allow a UNIQUE index (TEXT would require a prefix).
-- ============================================================================
CREATE TABLE IF NOT EXISTS `links` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT 'Primary key: unique link identifier',
  `url` VARCHAR(2048) NOT NULL COMMENT 'Canonical URL, unique across table',
  `title` VARCHAR(200) NOT NULL COMMENT 'Human-readable link title',
  `description` TEXT NULL COMMENT 'Optional link description/notes',
  `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT 'Creation timestamp',
  PRIMARY KEY (`id`),
  UNIQUE KEY `ux_links_url` (`url`)
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_unicode_ci
  COMMENT='Unique internet links (de-duplicated by URL)';

-- ============================================================================
-- Table: project_links
-- Junction table associating projects with links (many-to-many).
-- ============================================================================
CREATE TABLE IF NOT EXISTS `project_links` (
  `project_id` INT UNSIGNED NOT NULL COMMENT 'FK to projects.id',
  `link_id` INT UNSIGNED NOT NULL COMMENT 'FK to links.id',
  PRIMARY KEY (`project_id`, `link_id`),
  KEY `ix_project_links_link_id` (`link_id`),
  CONSTRAINT `fk_project_links_project`
    FOREIGN KEY (`project_id`) REFERENCES `projects`(`id`)
    ON DELETE CASCADE
    ON UPDATE CASCADE,
  CONSTRAINT `fk_project_links_link`
    FOREIGN KEY (`link_id`) REFERENCES `links`(`id`)
    ON DELETE CASCADE
    ON UPDATE CASCADE
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_unicode_ci
  COMMENT='Project-to-link associations (many-to-many)';

-- ============================================================================
-- Table: users_history
-- Stores audit trail for changes to users (insert/update/delete).
-- Tip: In MariaDB 10, JSON is an alias for LONGTEXT.
-- ============================================================================
CREATE TABLE IF NOT EXISTS `users_history` (
  `history_id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT 'Primary key: unique history entry',
  `user_id` INT UNSIGNED NULL COMMENT 'Affected user id at change time (nullable if user deleted)',
  `changed_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT 'When the change occurred',
  `changed_by` INT UNSIGNED NULL COMMENT 'Actor user id who performed the change (nullable for system)',
  `action` ENUM('INSERT','UPDATE','DELETE') NOT NULL COMMENT 'Type of DML action recorded',
  `old_data` JSON NULL COMMENT 'Pre-change snapshot as JSON (may be null on INSERT)',
  `new_data` JSON NULL COMMENT 'Post-change snapshot as JSON (may be null on DELETE)',
  PRIMARY KEY (`history_id`),
  KEY `ix_users_history_user_id` (`user_id`),
  KEY `ix_users_history_changed_by` (`changed_by`),
  CONSTRAINT `fk_users_history_user`
    FOREIGN KEY (`user_id`) REFERENCES `users`(`id`)
    ON DELETE SET NULL
    ON UPDATE CASCADE,
  CONSTRAINT `fk_users_history_changed_by`
    FOREIGN KEY (`changed_by`) REFERENCES `users`(`id`)
    ON DELETE SET NULL
    ON UPDATE CASCADE
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_unicode_ci
  COMMENT='Audit trail for users table';

-- ============================================================================
-- Table: projects_history
-- Stores audit trail for changes to projects (insert/update/delete).
-- ============================================================================
CREATE TABLE IF NOT EXISTS `projects_history` (
  `history_id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT 'Primary key: unique history entry',
  `project_id` INT UNSIGNED NULL COMMENT 'Affected project id at change time (nullable if project deleted)',
  `changed_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT 'When the change occurred',
  `changed_by` INT UNSIGNED NULL COMMENT 'Actor user id who performed the change (nullable for system)',
  `action` ENUM('INSERT','UPDATE','DELETE') NOT NULL COMMENT 'Type of DML action recorded',
  `old_data` JSON NULL COMMENT 'Pre-change snapshot as JSON (may be null on INSERT)',
  `new_data` JSON NULL COMMENT 'Post-change snapshot as JSON (may be null on DELETE)',
  PRIMARY KEY (`history_id`),
  KEY `ix_projects_history_project_id` (`project_id`),
  KEY `ix_projects_history_changed_by` (`changed_by`),
  CONSTRAINT `fk_projects_history_project`
    FOREIGN KEY (`project_id`) REFERENCES `projects`(`id`)
    ON DELETE SET NULL
    ON UPDATE CASCADE,
  CONSTRAINT `fk_projects_history_changed_by`
    FOREIGN KEY (`changed_by`) REFERENCES `users`(`id`)
    ON DELETE SET NULL
    ON UPDATE CASCADE
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_unicode_ci
  COMMENT='Audit trail for projects table';

-- ============================================================================
-- Table: links_history
-- Stores audit trail for changes to links (insert/update/delete).
-- ============================================================================
CREATE TABLE IF NOT EXISTS `links_history` (
  `history_id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT 'Primary key: unique history entry',
  `link_id` INT UNSIGNED NULL COMMENT 'Affected link id at change time (nullable if link deleted)',
  `changed_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT 'When the change occurred',
  `changed_by` INT UNSIGNED NULL COMMENT 'Actor user id who performed the change (nullable for system)',
  `action` ENUM('INSERT','UPDATE','DELETE') NOT NULL COMMENT 'Type of DML action recorded',
  `old_data` JSON NULL COMMENT 'Pre-change snapshot as JSON (may be null on INSERT)',
  `new_data` JSON NULL COMMENT 'Post-change snapshot as JSON (may be null on DELETE)',
  PRIMARY KEY (`history_id`),
  KEY `ix_links_history_link_id` (`link_id`),
  KEY `ix_links_history_changed_by` (`changed_by`),
  CONSTRAINT `fk_links_history_link`
    FOREIGN KEY (`link_id`) REFERENCES `links`(`id`)
    ON DELETE SET NULL
    ON UPDATE CASCADE,
  CONSTRAINT `fk_links_history_changed_by`
    FOREIGN KEY (`changed_by`) REFERENCES `users`(`id`)
    ON DELETE SET NULL
    ON UPDATE CASCADE
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_unicode_ci
  COMMENT='Audit trail for links table';

-- Restore FK checks
SET FOREIGN_KEY_CHECKS = 1;

-- ============================================================================
-- End of Schema Creation Script
-- ============================================================================
