-- Esquema MySQL para SafeMind AI
-- Ejecutar: mysql -u root -p < schema.sql

CREATE DATABASE IF NOT EXISTS safemind
    CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE safemind;

CREATE TABLE IF NOT EXISTS usuarios (
    id INT PRIMARY KEY AUTO_INCREMENT,
    nombre_usuario VARCHAR(100) UNIQUE NOT NULL,
    correo VARCHAR(150) UNIQUE NOT NULL,
    hash_contrasena TEXT NOT NULL,
    rol VARCHAR(20) DEFAULT 'usuario',
    creado_en TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS chats (
    id INT PRIMARY KEY AUTO_INCREMENT,
    usuario_id INT NOT NULL,
    mensaje_usuario TEXT NOT NULL,
    respuesta_ia TEXT NOT NULL,
    nivel_riesgo VARCHAR(20) DEFAULT 'BAJO',
    emocion_detectada VARCHAR(50),
    puntaje_toxicidad FLOAT DEFAULT 0.0,
    creado_en TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (usuario_id) REFERENCES usuarios(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS emociones (
    id INT PRIMARY KEY AUTO_INCREMENT,
    usuario_id INT NOT NULL,
    emocion VARCHAR(50) NOT NULL,
    intensidad FLOAT DEFAULT 0.0,
    contexto TEXT,
    creado_en TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (usuario_id) REFERENCES usuarios(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS reportes (
    id INT PRIMARY KEY AUTO_INCREMENT,
    usuario_id INT NOT NULL,
    tipo VARCHAR(50) NOT NULL,
    descripcion TEXT,
    estado VARCHAR(20) DEFAULT 'abierto',
    creado_en TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (usuario_id) REFERENCES usuarios(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS alertas (
    id INT PRIMARY KEY AUTO_INCREMENT,
    usuario_id INT NOT NULL,
    nivel VARCHAR(20) NOT NULL,
    mensaje TEXT NOT NULL,
    atendida BOOLEAN DEFAULT FALSE,
    creado_en TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (usuario_id) REFERENCES usuarios(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS recursos (
    id INT PRIMARY KEY AUTO_INCREMENT,
    titulo VARCHAR(200) NOT NULL,
    descripcion TEXT,
    telefono VARCHAR(50),
    url VARCHAR(300),
    pais VARCHAR(50),
    categoria VARCHAR(50)
);

-- Datos iniciales: líneas de ayuda en español.
INSERT INTO recursos (titulo, descripcion, telefono, url, pais, categoria) VALUES
('Línea 024 - Conducta Suicida', 'Atención 24/7 a personas con ideación suicida', '024', 'https://024.sanidad.gob.es', 'España', 'suicidio'),
('SAPTEL', 'Sistema Nacional de Apoyo Psicológico por Teléfono', '800 290 0024', 'https://saptel.org.mx', 'México', 'suicidio'),
('Centro de Asistencia al Suicida', 'Apoyo emocional y prevención del suicidio', '135', 'https://www.casbuenosaires.com.ar', 'Argentina', 'suicidio'),
('Teléfono ANAR', 'Ayuda a niños y adolescentes en riesgo', '900 20 20 10', 'https://www.anar.org', 'España', 'acoso'),
('Telefono de la Esperanza', 'Apoyo emocional gratuito', '717 003 717', 'https://telefonodelaesperanza.org', 'España', 'ansiedad');
