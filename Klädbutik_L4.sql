-- Lektion 4: INDEX, TRIGGERS & CONSTRAINTS
USE Kladbutik;

-- Skapa ett index för e-postadresser
CREATE INDEX idx_email ON Kunder(Email);

-- Visa befintliga index
SHOW INDEX FROM Kunder;


-- Visar tabellens struktur, men inte CHECK-constraints
DESCRIBE Produkter;

-- Visar hela tabelldefinitionen inklusive constraints
SHOW CREATE TABLE Produkter;

-- För att ändra en constraint behöver vi lägga till
-- en ny och ta bort den tidigare.
ALTER TABLE Produkter
ADD CONSTRAINT check_pris CHECK (Pris > 50);

-- Ta bort den tidigare constrainten
ALTER TABLE Produkter
DROP CONSTRAINT produkter_chk_1;

-- Testa med ett ogiltigt pris
INSERT INTO Produkter (Namn, Pris, Kategori)
VALUES ('test_pris', 0, 'Kläder');


-- Lägg till lagerstatus med standardvärdet 10
ALTER TABLE Produkter
ADD COLUMN Lagerstatus INT DEFAULT 10;

-- Kontrollera att lagerstatus finns
SELECT * FROM Produkter;


-- Trigger: Uppdatera lagerstatus vid en ny orderrad
CREATE TRIGGER uppdatera_lager
AFTER INSERT ON Orderrader
FOR EACH ROW
UPDATE Produkter
SET Lagerstatus = Lagerstatus - NEW.Antal
WHERE ProduktID = NEW.ProduktID;

-- Visa befintliga triggers
SHOW TRIGGERS;

-- Testa triggern
INSERT INTO Orderrader (OrderID, ProduktID, Antal, Pris)
VALUES (1, 1, 1, 199.99);

-- Kontrollera att lagersaldot har uppdaterats
SELECT * FROM Produkter
WHERE ProduktID = 1;


-- Trigger: Logga nya kunder i en separat loggtabell
CREATE TABLE Kundlogg (
    LoggID INT AUTO_INCREMENT PRIMARY KEY,
    KundID INT,
    Registreringsdatum TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (KundID) REFERENCES Kunder(KundID)
);

-- Skapa triggern som loggar nya kunder
CREATE TRIGGER logga_ny_kund
AFTER INSERT ON Kunder
FOR EACH ROW
INSERT INTO Kundlogg (KundID)
VALUES (NEW.KundID);

-- Testa triggern
INSERT INTO Kunder (Namn, Email)
VALUES ('Maria Karlsson', 'maria@email.com');

-- Kontrollera att kunden har loggats
SELECT * FROM Kundlogg;
