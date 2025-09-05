DROP DATABASE IF EXISTS biblioteka;
CREATE DATABASE biblioteka;
USE biblioteka;

CREATE TABLE kategorie (
  id INT AUTO_INCREMENT PRIMARY KEY,
  nazwa VARCHAR(100) NOT NULL
);

CREATE TABLE autorzy (
  id INT AUTO_INCREMENT PRIMARY KEY,
  imie VARCHAR(100) NOT NULL,
  nazwisko VARCHAR(100) NOT NULL
);

CREATE TABLE czytelnicy (
  id INT AUTO_INCREMENT PRIMARY KEY,
  imie VARCHAR(100) NOT NULL,
  nazwisko VARCHAR(100) NOT NULL
);

CREATE TABLE ksiazki (
  id INT AUTO_INCREMENT PRIMARY KEY,
  kategoria_id INT NOT NULL,
  autor_id INT NOT NULL,
  tytul TEXT NOT NULL,
  ilosc_egzemplarzy INT NOT NULL,
  FOREIGN KEY (kategoria_id) REFERENCES kategorie(id),
  FOREIGN KEY (autor_id) REFERENCES autorzy(id),
  CHECK (ilosc_egzemplarzy >= 0)
);

CREATE TABLE wypozyczenia (
  id INT AUTO_INCREMENT PRIMARY KEY,
  ksiazka_id INT NOT NULL,
  czytelnik_id INT NOT NULL,
  data_wypozyczenia DATE NOT NULL,
  status ENUM('zwrócona', 'niezwrócona') NOT NULL,
  FOREIGN KEY (ksiazka_id) REFERENCES ksiazki(id),
  FOREIGN KEY (czytelnik_id) REFERENCES czytelnicy(id)
);

CREATE TABLE logi (
  id INT AUTO_INCREMENT PRIMARY KEY,
  data TIMESTAMP NOT NULL,
  tresc TEXT NOT NULL
);

CREATE TABLE zamowienia (
  id_zamowienia INT AUTO_INCREMENT PRIMARY KEY,
  ksiazka_id INT NOT NULL,
  ilosc_egzemplarzy INT NOT NULL,
  FOREIGN KEY (ksiazka_id) REFERENCES ksiazki(id),
  CHECK (ilosc_egzemplarzy > 0)
);

CREATE TABLE kary_do_zaplaty (
  id_kary INT AUTO_INCREMENT PRIMARY KEY,
  czytelnik_id INT NOT NULL,
  wysokosc DECIMAL(10,2) NOT NULL,
  FOREIGN KEY (czytelnik_id) REFERENCES czytelnicy(id)
);

INSERT INTO kategorie (nazwa) VALUES
  ('Fantastyka'),
  ('Historia alternatywna'),
  ('Cyberpunk'),
  ('Ekologiczny horror'),
  ('Baśnie kosmiczne');

INSERT INTO autorzy (imie, nazwisko) VALUES
  ('Zenobiusz', 'Rąbalski'),
  ('Filomena', 'Żmudzińska'),
  ('Eustachy', 'Ziemkiewicz'),
  ('Damaris', 'Brzęczyszczykiewicz'),
  ('Włodzimierz', 'Pętelka');

INSERT INTO czytelnicy (imie, nazwisko) VALUES
  ('Apolinary', 'Glapiński'),
  ('Łucja', 'Grząska'),
  ('Bonawentura', 'Świerczewski'),
  ('Teofila', 'Chrzanowska'),
  ('Klemens', 'Żołądkowski'),
  ('Barnaba', 'Kłębuszek'),
  ('Sylwia', 'Mruczek'),
  ('Cezary', 'Mątwiak'),
  ('Wanda', 'Bździuch'),
  ('Ignacy', 'Dzykowski');

INSERT INTO ksiazki (kategoria_id, autor_id, tytul, ilosc_egzemplarzy) VALUES
  (1, 1, 'Smok spod Łazarza', 3),
  (1, 2, 'Wrota podwójnej tęczy', 5),
  (2, 3, 'Cesarstwo na Antarktydzie', 2),
  (2, 4, 'Napoleon vs. Tesla', 4),
  (3, 5, 'Neonowe popioły', 6),
  (3, 1, 'Mroczne sny Szyma', 1),
  (4, 2, 'Rośliny zemsty', 7),
  (4, 3, 'Szmaragdowa zaraza', 2),
  (5, 4, 'Księżycowe opowieści', 8),
  (5, 5, 'Galaktyczne baśnie ludów', 3),
  (1, 3, 'Elf w kawiarni', 4),
  (2, 5, 'Alternatywna Polska Ludowa', 5),
  (3, 2, 'Androidy w deszczu', 2),
  (4, 1, 'Zielona apokalipsa', 3),
  (5, 3, 'Kosmiczne przysłowia', 6);

INSERT INTO wypozyczenia (ksiazka_id, czytelnik_id, data_wypozyczenia, status) VALUES
  (1, 1, '2025-05-10', 'niezwrócona'),
  (3, 2, '2025-05-12', 'zwrócona'),
  (5, 3, '2025-05-15', 'niezwrócona'),
  (2, 4, '2025-05-16', 'niezwrócona'),
  (7, 5, '2025-05-17', 'niezwrócona'),
  (9, 1, '2025-05-18', 'zwrócona'),
  (4, 2, '2025-05-19', 'niezwrócona'),
  (6, 3, '2025-05-20', 'niezwrócona'),
  (10, 4, '2025-05-21', 'niezwrócona'),
  (12, 5, '2025-05-22', 'niezwrócona');

INSERT INTO zamowienia (ksiazka_id, ilosc_egzemplarzy) VALUES
  (1, 2),
  (2, 1),
  (3, 4),
  (4, 3),
  (5, 5),
  (6, 1),
  (7, 2),
  (8, 6),
  (9, 3),
  (10, 2);

INSERT INTO kary_do_zaplaty (czytelnik_id, wysokosc) VALUES
  (2, 4.50),
  (4, 1.25),
  (6, 6.00),
  (8, 0.99),
  (10, 12.30);

DELIMITER //

CREATE PROCEDURE wypozycz(
  IN p_czytelnik_id INT,
  IN p_ksiazka_id INT
)
BEGIN
  INSERT INTO wypozyczenia(
    ksiazka_id,
    czytelnik_id,
    data_wypozyczenia,
    status
  ) VALUES (
    p_ksiazka_id,
    p_czytelnik_id,
    CURDATE(),
    'niezwrócona'
  );
END//

CREATE TRIGGER przed_wypozyczeniem
BEFORE INSERT ON wypozyczenia
FOR EACH ROW
BEGIN
  IF NOT EXISTS (SELECT 1 FROM ksiazki WHERE id = NEW.ksiazka_id) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Książka nie istnieje';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM czytelnicy WHERE id = NEW.czytelnik_id) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Czytelnik nie istnieje';
  END IF;
  IF (SELECT ilosc_egzemplarzy FROM ksiazki WHERE id = NEW.ksiazka_id) < 1 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Brak dostępnych egzemplarzy';
  END IF;
END//

CREATE TRIGGER po_wypozyczeniu
AFTER INSERT ON wypozyczenia
FOR EACH ROW
BEGIN
  UPDATE ksiazki
    SET ilosc_egzemplarzy = ilosc_egzemplarzy - 1
    WHERE id = NEW.ksiazka_id;
  INSERT INTO logi(data, tresc)
    VALUES (NOW(), CONCAT('Wypożyczenie: czytelnik ', NEW.czytelnik_id, ', książka ', NEW.ksiazka_id));
END//

CREATE PROCEDURE zwrot(
  IN p_czytelnik_id INT,
  IN p_ksiazka_id INT
)
BEGIN
  UPDATE wypozyczenia
    SET status = 'zwrócona'
    WHERE ksiazka_id = p_ksiazka_id
      AND czytelnik_id = p_czytelnik_id
      AND status = 'niezwrócona';
  IF ROW_COUNT() = 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Brak wypożyczenia do zwrotu';
  END IF;
END//

CREATE TRIGGER przed_zwrotem
BEFORE UPDATE ON wypozyczenia
FOR EACH ROW
BEGIN
  IF NEW.status = 'zwrócona' AND OLD.status <> 'zwrócona' THEN
    IF NOT EXISTS (SELECT 1 FROM czytelnicy WHERE id = NEW.czytelnik_id) THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Czytelnik nie istnieje';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM ksiazki WHERE id = NEW.ksiazka_id) THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Książka nie istnieje';
    END IF;
    IF OLD.status <> 'niezwrócona' THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'To nie jest aktywne wypożyczenie';
    END IF;
  END IF;
END//

CREATE TRIGGER po_zwrocie
AFTER UPDATE ON wypozyczenia
FOR EACH ROW
BEGIN
  IF NEW.status = 'zwrócona' AND OLD.status <> 'zwrócona' THEN
    UPDATE ksiazki
      SET ilosc_egzemplarzy = ilosc_egzemplarzy + 1
      WHERE id = NEW.ksiazka_id;
    INSERT INTO logi(data, tresc)
      VALUES (NOW(), CONCAT('Zwrot: czytelnik ', NEW.czytelnik_id, ', książka ', NEW.ksiazka_id));
  END IF;
END//

DELIMITER ;



SELECT w.id AS id_wypozyczenia, c.imie, c.nazwisko, k.tytul
FROM wypozyczenia w, czytelnicy c, ksiazki k
WHERE w.czytelnik_id = c.id
  AND w.ksiazka_id = k.id;

SELECT ks.tytul, kat.nazwa AS kategoria, a.imie, a.nazwisko
FROM ksiazki ks
  NATURAL JOIN kategorie kat
  NATURAL JOIN autorzy a;

SELECT w.id AS id_wypozyczenia, k.tytul, a.imie, a.nazwisko
FROM wypozyczenia w
  INNER JOIN ksiazki k ON w.ksiazka_id = k.id
  INNER JOIN autorzy a ON k.autor_id = a.id;

SELECT c.id AS czytelnik_id, c.imie, c.nazwisko, w.status, kat.nazwa AS kategoria
FROM czytelnicy c
  LEFT OUTER JOIN wypozyczenia w ON c.id = w.czytelnik_id
  LEFT OUTER JOIN ksiazki ks ON w.ksiazka_id = ks.id
  LEFT OUTER JOIN kategorie kat ON ks.kategoria_id = kat.id;

SELECT z.id_zamowienia, ks.tytul, au.imie, au.nazwisko
FROM zamowienia z
  RIGHT OUTER JOIN ksiazki ks ON z.ksiazka_id = ks.id
  RIGHT OUTER JOIN autorzy au ON ks.autor_id = au.id;


SELECT kat.nazwa, SUM(k.ilosc_egzemplarzy) AS calkowita_ilosc
FROM ksiazki k
  JOIN kategorie kat ON k.kategoria_id = kat.id
GROUP BY kat.id;

SELECT a.imie, a.nazwisko, COUNT(k.id) AS liczba_ksiazek
FROM autorzy a
  JOIN ksiazki k ON a.id = k.autor_id
GROUP BY a.id
HAVING COUNT(k.id) > 2;

SELECT COUNT(*) AS liczba_wypozyczen
FROM wypozyczenia
WHERE data_wypozyczenia BETWEEN '2025-05-10' AND '2025-05-20';

SELECT c.id, c.imie, c.nazwisko, COUNT(w.id) AS ilosc_wypozyczen
FROM czytelnicy c
  LEFT JOIN wypozyczenia w ON c.id = w.czytelnik_id
WHERE c.imie LIKE 'A%'
GROUP BY c.id;

SELECT k.tytul, kat.nazwa AS kategoria, k.ilosc_egzemplarzy
FROM ksiazki k
  JOIN kategorie kat ON k.kategoria_id = kat.id
ORDER BY k.ilosc_egzemplarzy DESC;

