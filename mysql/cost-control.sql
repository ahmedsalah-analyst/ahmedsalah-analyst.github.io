CREATE DATABASE IF NOT EXISTS cost_control;
USE cost_control;

CREATE TABLE departments (
    department_id INT AUTO_INCREMENT PRIMARY KEY,
    department_name VARCHAR(100) NOT NULL UNIQUE,
    manager_name VARCHAR(100)
);

CREATE TABLE cost_categories (
    category_id INT AUTO_INCREMENT PRIMARY KEY,
    category_name VARCHAR(100) NOT NULL UNIQUE,
    is_fixed_cost BOOLEAN NOT NULL DEFAULT FALSE
);

CREATE TABLE budget_plan (
    plan_id INT AUTO_INCREMENT PRIMARY KEY,
    department_id INT NOT NULL,
    category_id INT NOT NULL,
    fiscal_year YEAR NOT NULL,
    fiscal_month TINYINT NOT NULL CHECK (fiscal_month BETWEEN 1 AND 12),
    planned_amount DECIMAL(12,2) NOT NULL CHECK (planned_amount >= 0),
    CONSTRAINT fk_plan_department FOREIGN KEY (department_id) REFERENCES departments(department_id),
    CONSTRAINT fk_plan_category FOREIGN KEY (category_id) REFERENCES cost_categories(category_id),
    CONSTRAINT uq_plan UNIQUE (department_id, category_id, fiscal_year, fiscal_month)
);

CREATE TABLE actual_costs (
    actual_id INT AUTO_INCREMENT PRIMARY KEY,
    department_id INT NOT NULL,
    category_id INT NOT NULL,
    transaction_date DATE NOT NULL,
    amount DECIMAL(12,2) NOT NULL CHECK (amount >= 0),
    note VARCHAR(255),
    CONSTRAINT fk_actual_department FOREIGN KEY (department_id) REFERENCES departments(department_id),
    CONSTRAINT fk_actual_category FOREIGN KEY (category_id) REFERENCES cost_categories(category_id)
);

CREATE TABLE variance_report (
    variance_id INT AUTO_INCREMENT PRIMARY KEY,
    plan_id INT NOT NULL,
    total_actual DECIMAL(12,2) NOT NULL,
    variance_amount DECIMAL(12,2) NOT NULL,
    variance_percent DECIMAL(6,2) NOT NULL,
    status ENUM('Under Budget', 'Over Budget', 'On Target') NOT NULL,
    generated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_variance_plan FOREIGN KEY (plan_id) REFERENCES budget_plan(plan_id)
);

SELECT
    bp.plan_id,
    d.department_name,
    c.category_name,
    bp.fiscal_year,
    bp.fiscal_month,
    bp.planned_amount,
    COALESCE(SUM(ac.amount), 0) AS total_actual,
    COALESCE(SUM(ac.amount), 0) - bp.planned_amount AS variance_amount,
    ROUND(((COALESCE(SUM(ac.amount), 0) - bp.planned_amount) / NULLIF(bp.planned_amount, 0)) * 100, 2) AS variance_percent
FROM budget_plan bp
JOIN departments d ON bp.department_id = d.department_id
JOIN cost_categories c ON bp.category_id = c.category_id
LEFT JOIN actual_costs ac
    ON ac.department_id = bp.department_id
   AND ac.category_id = bp.category_id
   AND YEAR(ac.transaction_date) = bp.fiscal_year
   AND MONTH(ac.transaction_date) = bp.fiscal_month
GROUP BY bp.plan_id, d.department_name, c.category_name, bp.fiscal_year, bp.fiscal_month, bp.planned_amount;
