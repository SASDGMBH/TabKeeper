-- ============================================================================
-- Link Management Database - Views Creation Script (MariaDB 10)
-- Purpose: Create API-friendly read-only views for core tables
-- ============================================================================

-- Safety: drop existing views before creating new ones
DROP VIEW IF EXISTS `view_users`;
DROP VIEW IF EXISTS `view_projects`;
DROP VIEW IF EXISTS `view_links`;
DROP VIEW IF EXISTS `view_project_links`;

-- ============================================================================
-- View: view_users
-- Purpose: Provide public user data without sensitive information.
-- ============================================================================
CREATE OR REPLACE VIEW `view_users` AS
SELECT 
    u.id COMMENT 'User ID',
    u.username COMMENT 'Username (unique)',
    u.role COMMENT 'Role: user/admin',
    u.created_at COMMENT 'User creation timestamp'
FROM `users` u;

-- ============================================================================
-- View: view_projects
-- Purpose: Show projects with their owner username.
-- ============================================================================
CREATE OR REPLACE VIEW `view_projects` AS
SELECT 
    p.id COMMENT 'Project ID',
    p.user_id COMMENT 'Owner user ID',
    u.username AS owner_username COMMENT 'Owner username',
    p.title COMMENT 'Project title',
    p.description COMMENT 'Project description',
    p.created_at COMMENT 'Project creation timestamp'
FROM `projects` p
JOIN `users` u ON p.user_id = u.id;

-- ============================================================================
-- View: view_links
-- Purpose: Show links with all associated project IDs in a comma-separated list.
-- ============================================================================
CREATE OR REPLACE VIEW `view_links` AS
SELECT 
    l.id COMMENT 'Link ID',
    l.url COMMENT 'URL',
    l.title COMMENT 'Link title',
    l.description COMMENT 'Link description',
    l.created_at COMMENT 'Link creation timestamp',
    GROUP_CONCAT(pl.project_id ORDER BY pl.project_id ASC) AS related_projects
FROM `links` l
LEFT JOIN `project_links` pl ON l.id = pl.link_id
GROUP BY l.id;

-- ============================================================================
-- View: view_project_links
-- Purpose: Show the association between projects and links with project and link details.
-- ============================================================================
CREATE OR REPLACE VIEW `view_project_links` AS
SELECT 
    pl.project_id COMMENT 'Project ID',
    p.title AS project_title COMMENT 'Project title',
    pl.link_id COMMENT 'Link ID',
    l.title AS link_title COMMENT 'Link title',
    l.url AS link_url COMMENT 'Link URL'
FROM `project_links` pl
JOIN `projects` p ON pl.project_id = p.id
JOIN `links` l ON pl.link_id = l.id;

-- ============================================================================
-- End of Views Creation Script
-- ============================================================================
