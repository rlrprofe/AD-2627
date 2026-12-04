-- Ejecutar con un usuario administrador (root)
CREATE DATABASE IF NOT EXISTS biblioteca_orm
  CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- Cambia CAMBIAR_PASSWORD por tu contraseña de prácticas
CREATE USER IF NOT EXISTS 'biblio_user'@'localhost'
  IDENTIFIED BY 'CAMBIAR_PASSWORD';

GRANT ALL PRIVILEGES ON biblioteca_orm.* TO 'biblio_user'@'localhost';
