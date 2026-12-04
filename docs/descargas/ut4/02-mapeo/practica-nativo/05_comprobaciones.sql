USE biblioteca_orm;

SHOW TABLES;
DESCRIBE libros;
SELECT * FROM libros ORDER BY id;

-- A partir del paso 12
SELECT * FROM autores ORDER BY id;
SELECT l.id, l.titulo, a.nombre AS autor
FROM libros l LEFT JOIN autores a ON a.id = l.autor_id
ORDER BY l.id;
