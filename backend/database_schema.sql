-- ============================================================================
-- Script SQL para el Sistema de Reclutamiento
-- Arquitectura: Domain-Driven Design (DDD)
-- Base de Datos: PostgreSQL
-- ============================================================================
-- Este script implementa el esquema completo de base de datos basado en el ERD
-- para el sistema de gestión de aplicaciones y entrevistas de posiciones.
-- Nomenclatura: PascalCase para tablas, camelCase para columnas (consistente con Prisma)
-- Normalización: Tablas de catálogo para valores repetitivos
-- ============================================================================

-- Eliminar tablas existentes en orden inverso de dependencias (si es necesario)
-- Descomentar solo si necesitas recrear todo desde cero
/*
DROP TABLE IF EXISTS Interview CASCADE;
DROP TABLE IF EXISTS Application CASCADE;
DROP TABLE IF EXISTS InterviewStep CASCADE;
DROP TABLE IF EXISTS Position CASCADE;
DROP TABLE IF EXISTS Employee CASCADE;
DROP TABLE IF EXISTS InterviewType CASCADE;
DROP TABLE IF EXISTS InterviewFlow CASCADE;
DROP TABLE IF EXISTS Company CASCADE;
DROP TABLE IF EXISTS Candidate CASCADE;
DROP TABLE IF EXISTS PositionStatus CASCADE;
DROP TABLE IF EXISTS ApplicationStatus CASCADE;
DROP TABLE IF EXISTS EmploymentType CASCADE;
DROP TABLE IF EXISTS Role CASCADE;
DROP TABLE IF EXISTS InterviewResult CASCADE;
*/

-- ============================================================================
-- TABLAS DE CATÁLOGO (Normalización - 3NF)
-- ============================================================================

-- Catálogo: Tipos de Empleo
CREATE TABLE IF NOT EXISTS EmploymentType (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    description TEXT,
    createdAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updatedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_employment_type_name ON EmploymentType(name);

COMMENT ON TABLE EmploymentType IS 'Catálogo de tipos de empleo (Full-time, Part-time, Contract, etc.)';
COMMENT ON COLUMN EmploymentType.id IS 'Identificador único del tipo de empleo';
COMMENT ON COLUMN EmploymentType.name IS 'Nombre del tipo de empleo';

-- Catálogo: Roles de Empleados
CREATE TABLE IF NOT EXISTS Role (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    description TEXT,
    createdAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updatedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_role_name ON Role(name);

COMMENT ON TABLE Role IS 'Catálogo de roles de empleados (Recruiter, Hiring Manager, Interviewer, etc.)';
COMMENT ON COLUMN Role.id IS 'Identificador único del rol';
COMMENT ON COLUMN Role.name IS 'Nombre del rol';

-- Catálogo: Estados de Posición
CREATE TABLE IF NOT EXISTS PositionStatus (
    id SERIAL PRIMARY KEY,
    name VARCHAR(50) NOT NULL UNIQUE,
    description TEXT,
    createdAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updatedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_position_status_name ON PositionStatus(name);

COMMENT ON TABLE PositionStatus IS 'Catálogo de estados de posiciones (draft, open, closed, cancelled)';
COMMENT ON COLUMN PositionStatus.id IS 'Identificador único del estado';
COMMENT ON COLUMN PositionStatus.name IS 'Nombre del estado';

-- Catálogo: Estados de Aplicación
CREATE TABLE IF NOT EXISTS ApplicationStatus (
    id SERIAL PRIMARY KEY,
    name VARCHAR(50) NOT NULL UNIQUE,
    description TEXT,
    createdAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updatedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_application_status_name ON ApplicationStatus(name);

COMMENT ON TABLE ApplicationStatus IS 'Catálogo de estados de aplicaciones (pending, reviewing, interviewing, etc.)';
COMMENT ON COLUMN ApplicationStatus.id IS 'Identificador único del estado';
COMMENT ON COLUMN ApplicationStatus.name IS 'Nombre del estado';

-- Catálogo: Resultados de Entrevista
CREATE TABLE IF NOT EXISTS InterviewResult (
    id SERIAL PRIMARY KEY,
    name VARCHAR(50) NOT NULL UNIQUE,
    description TEXT,
    createdAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updatedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_interview_result_name ON InterviewResult(name);

COMMENT ON TABLE InterviewResult IS 'Catálogo de resultados de entrevistas (pending, passed, failed, cancelled, no_show)';
COMMENT ON COLUMN InterviewResult.id IS 'Identificador único del resultado';
COMMENT ON COLUMN InterviewResult.name IS 'Nombre del resultado';

-- ============================================================================
-- DOMINIO: Company (Compañía)
-- ============================================================================
CREATE TABLE IF NOT EXISTS Company (
    id SERIAL PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    createdAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updatedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_company_name ON Company(name);

COMMENT ON TABLE Company IS 'Entidad que representa las compañías que ofrecen posiciones';
COMMENT ON COLUMN Company.id IS 'Identificador único de la compañía';
COMMENT ON COLUMN Company.name IS 'Nombre de la compañía';

-- ============================================================================
-- DOMINIO: InterviewType (Tipo de Entrevista)
-- ============================================================================
CREATE TABLE IF NOT EXISTS InterviewType (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    description TEXT,
    createdAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updatedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_interview_type_name ON InterviewType(name);

COMMENT ON TABLE InterviewType IS 'Catálogo de tipos de entrevistas (técnica, cultural, HR, etc.)';
COMMENT ON COLUMN InterviewType.id IS 'Identificador único del tipo de entrevista';
COMMENT ON COLUMN InterviewType.name IS 'Nombre del tipo de entrevista';

-- ============================================================================
-- DOMINIO: InterviewFlow (Flujo de Entrevistas)
-- ============================================================================
CREATE TABLE IF NOT EXISTS InterviewFlow (
    id SERIAL PRIMARY KEY,
    description VARCHAR(500),
    createdAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updatedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

COMMENT ON TABLE InterviewFlow IS 'Define el flujo de entrevistas que se aplicará a una posición';
COMMENT ON COLUMN InterviewFlow.id IS 'Identificador único del flujo de entrevistas';
COMMENT ON COLUMN InterviewFlow.description IS 'Descripción del flujo de entrevistas';

-- ============================================================================
-- DOMINIO: InterviewStep (Paso del Flujo de Entrevistas)
-- ============================================================================
CREATE TABLE IF NOT EXISTS InterviewStep (
    id SERIAL PRIMARY KEY,
    interviewFlowId INTEGER NOT NULL,
    interviewTypeId INTEGER NOT NULL,
    name VARCHAR(200) NOT NULL,
    orderIndex INTEGER NOT NULL,
    createdAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updatedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_interview_step_flow 
        FOREIGN KEY (interviewFlowId) 
        REFERENCES InterviewFlow(id) 
        ON DELETE CASCADE 
        ON UPDATE CASCADE,
    CONSTRAINT fk_interview_step_type 
        FOREIGN KEY (interviewTypeId) 
        REFERENCES InterviewType(id) 
        ON DELETE RESTRICT 
        ON UPDATE CASCADE,
    CONSTRAINT uq_interview_step_flow_order 
        UNIQUE (interviewFlowId, orderIndex)
);

CREATE INDEX idx_interview_step_flow ON InterviewStep(interviewFlowId);
CREATE INDEX idx_interview_step_type ON InterviewStep(interviewTypeId);
CREATE INDEX idx_interview_step_order ON InterviewStep(interviewFlowId, orderIndex);

COMMENT ON TABLE InterviewStep IS 'Pasos individuales que componen un flujo de entrevistas';
COMMENT ON COLUMN InterviewStep.id IS 'Identificador único del paso de entrevista';
COMMENT ON COLUMN InterviewStep.orderIndex IS 'Orden secuencial del paso en el flujo';

-- ============================================================================
-- DOMINIO: Employee (Empleado)
-- ============================================================================
CREATE TABLE IF NOT EXISTS Employee (
    id SERIAL PRIMARY KEY,
    companyId INTEGER NOT NULL,
    name VARCHAR(255) NOT NULL,
    email VARCHAR(255) NOT NULL,
    roleId INTEGER NOT NULL,
    isActive BOOLEAN DEFAULT TRUE,
    createdAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updatedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_employee_company 
        FOREIGN KEY (companyId) 
        REFERENCES Company(id) 
        ON DELETE RESTRICT 
        ON UPDATE CASCADE,
    CONSTRAINT fk_employee_role 
        FOREIGN KEY (roleId) 
        REFERENCES Role(id) 
        ON DELETE RESTRICT 
        ON UPDATE CASCADE,
    CONSTRAINT uq_employee_email UNIQUE (email)
);

CREATE INDEX idx_employee_company ON Employee(companyId);
CREATE INDEX idx_employee_email ON Employee(email);
CREATE INDEX idx_employee_role ON Employee(roleId);
CREATE INDEX idx_employee_active ON Employee(isActive) WHERE isActive = TRUE;

COMMENT ON TABLE Employee IS 'Empleados de las compañías que pueden conducir entrevistas';
COMMENT ON COLUMN Employee.id IS 'Identificador único del empleado';
COMMENT ON COLUMN Employee.companyId IS 'Referencia a la compañía que emplea';
COMMENT ON COLUMN Employee.roleId IS 'Referencia al rol del empleado';
COMMENT ON COLUMN Employee.isActive IS 'Indica si el empleado está activo';

-- ============================================================================
-- DOMINIO: Position (Posición/Empleo)
-- ============================================================================
CREATE TABLE IF NOT EXISTS Position (
    id SERIAL PRIMARY KEY,
    companyId INTEGER NOT NULL,
    interviewFlowId INTEGER NOT NULL,
    positionStatusId INTEGER NOT NULL,
    title VARCHAR(255) NOT NULL,
    description TEXT,
    isVisible BOOLEAN DEFAULT FALSE,
    location VARCHAR(255),
    jobDescription TEXT,
    requirements TEXT,
    responsibilities TEXT,
    salaryMin NUMERIC(10, 2),
    salaryMax NUMERIC(10, 2),
    employmentTypeId INTEGER,
    benefits TEXT,
    companyDescription TEXT,
    applicationDeadline DATE,
    contactInfo VARCHAR(500),
    createdAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updatedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_position_company 
        FOREIGN KEY (companyId) 
        REFERENCES Company(id) 
        ON DELETE RESTRICT 
        ON UPDATE CASCADE,
    CONSTRAINT fk_position_interview_flow 
        FOREIGN KEY (interviewFlowId) 
        REFERENCES InterviewFlow(id) 
        ON DELETE RESTRICT 
        ON UPDATE CASCADE,
    CONSTRAINT fk_position_status 
        FOREIGN KEY (positionStatusId) 
        REFERENCES PositionStatus(id) 
        ON DELETE RESTRICT 
        ON UPDATE CASCADE,
    CONSTRAINT fk_position_employment_type 
        FOREIGN KEY (employmentTypeId) 
        REFERENCES EmploymentType(id) 
        ON DELETE SET NULL 
        ON UPDATE CASCADE,
    CONSTRAINT chk_position_salary CHECK (salaryMin IS NULL OR salaryMax IS NULL OR salaryMin <= salaryMax)
);

CREATE INDEX idx_position_company ON Position(companyId);
CREATE INDEX idx_position_interview_flow ON Position(interviewFlowId);
CREATE INDEX idx_position_status ON Position(positionStatusId);
CREATE INDEX idx_position_employment_type ON Position(employmentTypeId);
CREATE INDEX idx_position_visible ON Position(isVisible) WHERE isVisible = TRUE;
CREATE INDEX idx_position_deadline ON Position(applicationDeadline) WHERE applicationDeadline IS NOT NULL;
CREATE INDEX idx_position_title ON Position(title);

COMMENT ON TABLE Position IS 'Posiciones de trabajo ofrecidas por las compañías';
COMMENT ON COLUMN Position.id IS 'Identificador único de la posición';
COMMENT ON COLUMN Position.positionStatusId IS 'Referencia al estado de la posición';
COMMENT ON COLUMN Position.isVisible IS 'Indica si la posición es visible públicamente';

-- ============================================================================
-- DOMINIO: Candidate (Candidato)
-- ============================================================================
-- Nota: Esta tabla puede ya existir. Se crea con IF NOT EXISTS para evitar errores.
CREATE TABLE IF NOT EXISTS Candidate (
    id SERIAL PRIMARY KEY,
    firstName VARCHAR(100) NOT NULL,
    lastName VARCHAR(100) NOT NULL,
    email VARCHAR(255) NOT NULL UNIQUE,
    phone VARCHAR(15),
    address VARCHAR(500),
    createdAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updatedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_candidate_email ON Candidate(email);
CREATE INDEX idx_candidate_name ON Candidate(lastName, firstName);

COMMENT ON TABLE Candidate IS 'Candidatos que aplican a posiciones';
COMMENT ON COLUMN Candidate.id IS 'Identificador único del candidato';
COMMENT ON COLUMN Candidate.email IS 'Email único del candidato';

-- ============================================================================
-- DOMINIO: Application (Aplicación)
-- ============================================================================
CREATE TABLE IF NOT EXISTS Application (
    id SERIAL PRIMARY KEY,
    positionId INTEGER NOT NULL,
    candidateId INTEGER NOT NULL,
    applicationStatusId INTEGER NOT NULL,
    applicationDate DATE NOT NULL DEFAULT CURRENT_DATE,
    notes TEXT,
    createdAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updatedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_application_position 
        FOREIGN KEY (positionId) 
        REFERENCES Position(id) 
        ON DELETE RESTRICT 
        ON UPDATE CASCADE,
    CONSTRAINT fk_application_candidate 
        FOREIGN KEY (candidateId) 
        REFERENCES Candidate(id) 
        ON DELETE RESTRICT 
        ON UPDATE CASCADE,
    CONSTRAINT fk_application_status 
        FOREIGN KEY (applicationStatusId) 
        REFERENCES ApplicationStatus(id) 
        ON DELETE RESTRICT 
        ON UPDATE CASCADE,
    CONSTRAINT uq_application_candidate_position UNIQUE (candidateId, positionId)
);

CREATE INDEX idx_application_position ON Application(positionId);
CREATE INDEX idx_application_candidate ON Application(candidateId);
CREATE INDEX idx_application_status ON Application(applicationStatusId);
CREATE INDEX idx_application_date ON Application(applicationDate);
CREATE INDEX idx_application_candidate_position ON Application(candidateId, positionId);

COMMENT ON TABLE Application IS 'Aplicaciones de candidatos a posiciones';
COMMENT ON COLUMN Application.id IS 'Identificador único de la aplicación';
COMMENT ON COLUMN Application.applicationStatusId IS 'Referencia al estado de la aplicación';
COMMENT ON COLUMN Application.applicationDate IS 'Fecha en que se realizó la aplicación';

-- ============================================================================
-- DOMINIO: Interview (Entrevista)
-- ============================================================================
CREATE TABLE IF NOT EXISTS Interview (
    id SERIAL PRIMARY KEY,
    applicationId INTEGER NOT NULL,
    interviewStepId INTEGER NOT NULL,
    employeeId INTEGER NOT NULL,
    interviewResultId INTEGER,
    interviewDate TIMESTAMP NOT NULL,
    score INTEGER,
    notes TEXT,
    createdAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updatedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_interview_application 
        FOREIGN KEY (applicationId) 
        REFERENCES Application(id) 
        ON DELETE CASCADE 
        ON UPDATE CASCADE,
    CONSTRAINT fk_interview_step 
        FOREIGN KEY (interviewStepId) 
        REFERENCES InterviewStep(id) 
        ON DELETE RESTRICT 
        ON UPDATE CASCADE,
    CONSTRAINT fk_interview_employee 
        FOREIGN KEY (employeeId) 
        REFERENCES Employee(id) 
        ON DELETE RESTRICT 
        ON UPDATE CASCADE,
    CONSTRAINT fk_interview_result 
        FOREIGN KEY (interviewResultId) 
        REFERENCES InterviewResult(id) 
        ON DELETE SET NULL 
        ON UPDATE CASCADE,
    CONSTRAINT chk_interview_score CHECK (score IS NULL OR (score >= 0 AND score <= 100))
);

CREATE INDEX idx_interview_application ON Interview(applicationId);
CREATE INDEX idx_interview_step ON Interview(interviewStepId);
CREATE INDEX idx_interview_employee ON Interview(employeeId);
CREATE INDEX idx_interview_result ON Interview(interviewResultId);
CREATE INDEX idx_interview_date ON Interview(interviewDate);
CREATE INDEX idx_interview_application_step ON Interview(applicationId, interviewStepId);

COMMENT ON TABLE Interview IS 'Entrevistas realizadas como parte del proceso de selección';
COMMENT ON COLUMN Interview.id IS 'Identificador único de la entrevista';
COMMENT ON COLUMN Interview.interviewResultId IS 'Referencia al resultado de la entrevista';
COMMENT ON COLUMN Interview.score IS 'Puntuación de la entrevista (0-100)';
COMMENT ON COLUMN Interview.interviewDate IS 'Fecha y hora programada de la entrevista';

-- ============================================================================
-- TRIGGERS PARA ACTUALIZACIÓN AUTOMÁTICA DE updatedAt
-- ============================================================================
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updatedAt = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ language 'plpgsql';

-- Aplicar trigger a todas las tablas con updatedAt
CREATE TRIGGER update_employment_type_updated_at BEFORE UPDATE ON EmploymentType
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_role_updated_at BEFORE UPDATE ON Role
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_position_status_updated_at BEFORE UPDATE ON PositionStatus
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_application_status_updated_at BEFORE UPDATE ON ApplicationStatus
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_interview_result_updated_at BEFORE UPDATE ON InterviewResult
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_company_updated_at BEFORE UPDATE ON Company
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_interview_type_updated_at BEFORE UPDATE ON InterviewType
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_interview_flow_updated_at BEFORE UPDATE ON InterviewFlow
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_interview_step_updated_at BEFORE UPDATE ON InterviewStep
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_employee_updated_at BEFORE UPDATE ON Employee
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_position_updated_at BEFORE UPDATE ON Position
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_candidate_updated_at BEFORE UPDATE ON Candidate
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_application_updated_at BEFORE UPDATE ON Application
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_interview_updated_at BEFORE UPDATE ON Interview
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- ============================================================================
-- DATOS INICIALES (SEED DATA) - OPCIONAL
-- ============================================================================
-- Descomentar y ajustar según necesidades

/*
-- Tipos de empleo comunes
INSERT INTO EmploymentType (name, description) VALUES
    ('Full-time', 'Tiempo completo'),
    ('Part-time', 'Tiempo parcial'),
    ('Contract', 'Contrato'),
    ('Internship', 'Prácticas'),
    ('Temporary', 'Temporal')
ON CONFLICT (name) DO NOTHING;

-- Roles de empleados comunes
INSERT INTO Role (name, description) VALUES
    ('Recruiter', 'Reclutador'),
    ('Hiring Manager', 'Gerente de contratación'),
    ('Interviewer', 'Entrevistador'),
    ('HR Manager', 'Gerente de recursos humanos'),
    ('Technical Lead', 'Líder técnico')
ON CONFLICT (name) DO NOTHING;

-- Estados de posición
INSERT INTO PositionStatus (name, description) VALUES
    ('draft', 'Borrador'),
    ('open', 'Abierta'),
    ('closed', 'Cerrada'),
    ('cancelled', 'Cancelada')
ON CONFLICT (name) DO NOTHING;

-- Estados de aplicación
INSERT INTO ApplicationStatus (name, description) VALUES
    ('pending', 'Pendiente'),
    ('reviewing', 'En revisión'),
    ('interviewing', 'En entrevistas'),
    ('offered', 'Oferta extendida'),
    ('accepted', 'Aceptada'),
    ('rejected', 'Rechazada'),
    ('withdrawn', 'Retirada')
ON CONFLICT (name) DO NOTHING;

-- Resultados de entrevista
INSERT INTO InterviewResult (name, description) VALUES
    ('pending', 'Pendiente'),
    ('passed', 'Aprobada'),
    ('failed', 'No aprobada'),
    ('cancelled', 'Cancelada'),
    ('no_show', 'No se presentó')
ON CONFLICT (name) DO NOTHING;

-- Tipos de entrevista comunes
INSERT INTO InterviewType (name, description) VALUES
    ('HR Screening', 'Entrevista inicial de recursos humanos'),
    ('Technical Interview', 'Entrevista técnica para evaluar habilidades'),
    ('Cultural Fit', 'Entrevista para evaluar fit cultural'),
    ('Final Round', 'Ronda final de entrevistas'),
    ('Panel Interview', 'Entrevista con panel de entrevistadores')
ON CONFLICT (name) DO NOTHING;
*/

-- ============================================================================
-- VISTAS ÚTILES (OPTIONAL - Para consultas comunes)
-- ============================================================================

-- Vista: Aplicaciones con información completa
CREATE OR REPLACE VIEW vw_applications_detail AS
SELECT 
    a.id AS application_id,
    a.applicationDate,
    aps.name AS application_status,
    a.notes AS application_notes,
    c.id AS candidate_id,
    c.firstName || ' ' || c.lastName AS candidate_name,
    c.email AS candidate_email,
    p.id AS position_id,
    p.title AS position_title,
    ps.name AS position_status,
    comp.id AS company_id,
    comp.name AS company_name
FROM Application a
INNER JOIN Candidate c ON a.candidateId = c.id
INNER JOIN Position p ON a.positionId = p.id
INNER JOIN Company comp ON p.companyId = comp.id
INNER JOIN ApplicationStatus aps ON a.applicationStatusId = aps.id
INNER JOIN PositionStatus ps ON p.positionStatusId = ps.id;

COMMENT ON VIEW vw_applications_detail IS 'Vista que muestra aplicaciones con información completa de candidato, posición y compañía';

-- Vista: Entrevistas con información completa
CREATE OR REPLACE VIEW vw_interviews_detail AS
SELECT 
    i.id AS interview_id,
    i.interviewDate,
    ir.name AS interview_result,
    i.score,
    i.notes AS interview_notes,
    a.id AS application_id,
    aps.name AS application_status,
    c.firstName || ' ' || c.lastName AS candidate_name,
    p.title AS position_title,
    comp.name AS company_name,
    ist.name AS interview_step_name,
    ist.orderIndex AS step_order,
    it.name AS interview_type,
    e.name AS interviewer_name,
    e.email AS interviewer_email,
    r.name AS interviewer_role
FROM Interview i
INNER JOIN Application a ON i.applicationId = a.id
INNER JOIN Candidate c ON a.candidateId = c.id
INNER JOIN Position p ON a.positionId = p.id
INNER JOIN Company comp ON p.companyId = comp.id
INNER JOIN ApplicationStatus aps ON a.applicationStatusId = aps.id
INNER JOIN InterviewStep ist ON i.interviewStepId = ist.id
INNER JOIN InterviewType it ON ist.interviewTypeId = it.id
INNER JOIN Employee e ON i.employeeId = e.id
INNER JOIN Role r ON e.roleId = r.id
LEFT JOIN InterviewResult ir ON i.interviewResultId = ir.id;

COMMENT ON VIEW vw_interviews_detail IS 'Vista que muestra entrevistas con información completa del proceso';

-- ============================================================================
-- FIN DEL SCRIPT
-- ============================================================================
