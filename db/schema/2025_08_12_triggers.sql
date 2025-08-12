-- ============================================================================
-- Link Management Database - Trigger Creation Script (MariaDB 10)
-- Purpose: Create triggers to log changes in users, projects, and links
-- ============================================================================

DELIMITER //

-- ============================================================================
-- USERS triggers
-- ============================================================================

CREATE TRIGGER trg_users_insert
AFTER INSERT ON users
FOR EACH ROW
BEGIN
  INSERT INTO users_history (user_id, changed_at, changed_by, action, old_data, new_data)
  VALUES (
    NEW.id,
    NOW(),
    NULL, -- API should set this if needed
    'INSERT',
    NULL,
    JSON_OBJECT(
      'id', NEW.id,
      'username', NEW.username,
      'role', NEW.role,
      'created_at', DATE_FORMAT(NEW.created_at, '%Y-%m-%d %H:%i:%s')
    )
  );
END;
//

CREATE TRIGGER trg_users_update
AFTER UPDATE ON users
FOR EACH ROW
BEGIN
  INSERT INTO users_history (user_id, changed_at, changed_by, action, old_data, new_data)
  VALUES (
    NEW.id,
    NOW(),
    NULL,
    'UPDATE',
    JSON_OBJECT(
      'id', OLD.id,
      'username', OLD.username,
      'role', OLD.role,
      'created_at', DATE_FORMAT(OLD.created_at, '%Y-%m-%d %H:%i:%s')
    ),
    JSON_OBJECT(
      'id', NEW.id,
      'username', NEW.username,
      'role', NEW.role,
      'created_at', DATE_FORMAT(NEW.created_at, '%Y-%m-%d %H:%i:%s')
    )
  );
END;
//

CREATE TRIGGER trg_users_delete
AFTER DELETE ON users
FOR EACH ROW
BEGIN
  INSERT INTO users_history (user_id, changed_at, changed_by, action, old_data, new_data)
  VALUES (
    OLD.id,
    NOW(),
    NULL,
    'DELETE',
    JSON_OBJECT(
      'id', OLD.id,
      'username', OLD.username,
      'role', OLD.role,
      'created_at', DATE_FORMAT(OLD.created_at, '%Y-%m-%d %H:%i:%s')
    ),
    NULL
  );
END;
//

-- ============================================================================
-- PROJECTS triggers
-- ============================================================================

CREATE TRIGGER trg_projects_insert
AFTER INSERT ON projects
FOR EACH ROW
BEGIN
  INSERT INTO projects_history (project_id, changed_at, changed_by, action, old_data, new_data)
  VALUES (
    NEW.id,
    NOW(),
    NULL,
    'INSERT',
    NULL,
    JSON_OBJECT(
      'id', NEW.id,
      'user_id', NEW.user_id,
      'title', NEW.title,
      'description', NEW.description,
      'created_at', DATE_FORMAT(NEW.created_at, '%Y-%m-%d %H:%i:%s')
    )
  );
END;
//

CREATE TRIGGER trg_projects_update
AFTER UPDATE ON projects
FOR EACH ROW
BEGIN
  INSERT INTO projects_history (project_id, changed_at, changed_by, action, old_data, new_data)
  VALUES (
    NEW.id,
    NOW(),
    NULL,
    'UPDATE',
    JSON_OBJECT(
      'id', OLD.id,
      'user_id', OLD.user_id,
      'title', OLD.title,
      'description', OLD.description,
      'created_at', DATE_FORMAT(OLD.created_at, '%Y-%m-%d %H:%i:%s')
    ),
    JSON_OBJECT(
      'id', NEW.id,
      'user_id', NEW.user_id,
      'title', NEW.title,
      'description', NEW.description,
      'created_at', DATE_FORMAT(NEW.created_at, '%Y-%m-%d %H:%i:%s')
    )
  );
END;
//

CREATE TRIGGER trg_projects_delete
AFTER DELETE ON projects
FOR EACH ROW
BEGIN
  INSERT INTO projects_history (project_id, changed_at, changed_by, action, old_data, new_data)
  VALUES (
    OLD.id,
    NOW(),
    NULL,
    'DELETE',
    JSON_OBJECT(
      'id', OLD.id,
      'user_id', OLD.user_id,
      'title', OLD.title,
      'description', OLD.description,
      'created_at', DATE_FORMAT(OLD.created_at, '%Y-%m-%d %H:%i:%s')
    ),
    NULL
  );
END;
//

-- ============================================================================
-- LINKS triggers
-- ============================================================================

CREATE TRIGGER trg_links_insert
AFTER INSERT ON links
FOR EACH ROW
BEGIN
  INSERT INTO links_history (link_id, changed_at, changed_by, action, old_data, new_data)
  VALUES (
    NEW.id,
    NOW(),
    NULL,
    'INSERT',
    NULL,
    JSON_OBJECT(
      'id', NEW.id,
      'url', NEW.url,
      'title', NEW.title,
      'description', NEW.description,
      'created_at', DATE_FORMAT(NEW.created_at, '%Y-%m-%d %H:%i:%s')
    )
  );
END;
//

CREATE TRIGGER trg_links_update
AFTER UPDATE ON links
FOR EACH ROW
BEGIN
  INSERT INTO links_history (link_id, changed_at, changed_by, action, old_data, new_data)
  VALUES (
    NEW.id,
    NOW(),
    NULL,
    'UPDATE',
    JSON_OBJECT(
      'id', OLD.id,
      'url', OLD.url,
      'title', OLD.title,
      'description', OLD.description,
      'created_at', DATE_FORMAT(OLD.created_at, '%Y-%m-%d %H:%i:%s')
    ),
    JSON_OBJECT(
      'id', NEW.id,
      'url', NEW.url,
      'title', NEW.title,
      'description', NEW.description,
      'created_at', DATE_FORMAT(NEW.created_at, '%Y-%m-%d %H:%i:%s')
    )
  );
END;
//

CREATE TRIGGER trg_links_delete
AFTER DELETE ON links
FOR EACH ROW
BEGIN
  INSERT INTO links_history (link_id, changed_at, changed_by, action, old_data, new_data)
  VALUES (
    OLD.id,
    NOW(),
    NULL,
    'DELETE',
    JSON_OBJECT(
      'id', OLD.id,
      'url', OLD.url,
      'title', OLD.title,
      'description', OLD.description,
      'created_at', DATE_FORMAT(OLD.created_at, '%Y-%m-%d %H:%i:%s')
    ),
    NULL
  );
END;
//

DELIMITER ;
