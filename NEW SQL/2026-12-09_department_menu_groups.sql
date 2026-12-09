-- Which menu groups each department sees (Settings > Roles & Permissions).
-- A department with no rows keeps the old behaviour (menu chosen by department name).
-- Safe to run more than once.
CREATE TABLE IF NOT EXISTS department_menu_groups (
    department_id BIGINT      NOT NULL REFERENCES departments(id) ON DELETE CASCADE,
    menu_group    VARCHAR(40) NOT NULL,
    PRIMARY KEY (department_id, menu_group)
);

-- the API connects as ims_app
GRANT SELECT, INSERT, UPDATE, DELETE ON department_menu_groups TO ims_app;

-- check
SELECT d.name, string_agg(g.menu_group, ', ' ORDER BY g.menu_group) AS menu_groups
FROM departments d LEFT JOIN department_menu_groups g ON g.department_id = d.id
GROUP BY d.name ORDER BY d.name;
