-- Ejecutar al empezar el paso 12 (una sola vez)
SET NAMES utf8mb4;
USE biblioteca_orm;

CREATE TABLE autores (
  id     BIGINT AUTO_INCREMENT PRIMARY KEY,
  nombre VARCHAR(100) NOT NULL
);

INSERT INTO autores (id, nombre) VALUES
  (1, 'Miguel de Cervantes'),
  (2, 'Leopoldo Alas'),
  (3, 'Benito Pérez Galdós'),
  (4, 'Miguel de Unamuno');

ALTER TABLE libros
  ADD COLUMN autor_id BIGINT NULL,
  ADD CONSTRAINT fk_libro_autor FOREIGN KEY (autor_id) REFERENCES autores(id);

UPDATE libros SET autor_id = 1 WHERE isbn = 'ISBN-001';
UPDATE libros SET autor_id = 2 WHERE isbn = 'ISBN-002';
UPDATE libros SET autor_id = 3 WHERE isbn = 'ISBN-003';
UPDATE libros SET autor_id = 4 WHERE isbn = 'ISBN-004';
