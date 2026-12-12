-- Question 1
CREATE TABLE Customers(
	first_name VARCHAR(20),
	last_name VARCHAR(20),
    birthday DATE,
    c_id INT, CONSTRAINT PK_Customer PRIMARY KEY(c_id)
);
CREATE TABLE Employees(
	first_name VARCHAR(20),
    last_name VARCHAR(20),
    birthday DATE,
    e_id INT, CONSTRAINT PK_Employee PRIMARY KEY(e_id)
);
CREATE TABLE Deals(
	value INT,
	d_id INT, CONSTRAINT PK_Deal PRIMARY KEY(d_id)
);
CREATE TABLE TypesInDeals(
	d_id INT, CONSTRAINT FK_TypesInDeals FOREIGN KEY(d_id) REFERENCES Deals(d_id),
    type VARCHAR(20), CONSTRAINT PK_TypesInDeals PRIMARY KEY(type)
);
CREATE TABLE Stock (
	amount INT,
    type VARCHAR(20), CONSTRAINT FK_Stock FOREIGN KEY(type) REFERENCES TypesInDeals(type),
    name VARCHAR(20), CONSTRAINT PK_Stock PRIMARY KEY(name)
);
CREATE TABLE Transactions(
	date DATE,
    challenge BOOL,
    c_id INT, CONSTRAINT FK_TransactionsC FOREIGN KEY(c_id) REFERENCES Customers(c_id),
    e_id INT, CONSTRAINT FK_TransactionsE FOREIGN KEY(e_id) REFERENCES Employees(e_id),
    t_id INT, CONSTRAINT PK_Transactions PRIMARY KEY(t_id)
);
CREATE TABLE ItemsInTransactions(
	name VARCHAR(20), CONSTRAINT FK_ItemsInTransN FOREIGN KEY(name) REFERENCES Stock(name),
    cost INT,
    t_id INT, CONSTRAINT FK_ItemasInTransE FOREIGN KEY(t_id) REFERENCES Transactions(t_id)
);

-- Question 2
INSERT INTO Customers(first_name, last_name, birthday, c_id) VALUES("Ben", "Thompson", "1992-07-21", 6);
INSERT INTO Employees(first_name, last_name, birthday, e_id) VALUES("Rita", "Davies", "2000-10-7", 5);
INSERT INTO Transactions(date, challenge, c_id, e_id, t_id) VALUES("2025-09-07", 0, 6, 5, 18);
INSERT INTO Stock(amount, name) VALUES (7, "Newspaper");
INSERT INTO Stock(amount, name) VALUES (4, "Pen");
INSERT INTO ItemsInTransactions(name, cost, t_id) VALUES ("Newspaper", 149, 18);
INSERT INTO ItemsInTransactions(name, cost, t_id) VALUES ("Pen", 99, 18);

-- Question 3
CREATE VIEW August2025SalesByDavid 
AS SELECT COUNT(*) "number_of_sales" FROM Transactions 
WHERE e_id=4 AND (date BETWEEN "2025-08-01" AND "2025-08-31");


-- Question 4
CREATE VIEW Above25 
AS SELECT t_id, challenge, IF(DATEDIFF(date, birthday) > 9132, "1", "0") "above_25"
FROM (ItemsInTransactions NATURAL JOIN Transactions) NATURAL JOIN Stock NATURAL JOIN Customers
WHERE type = "alcohol" 
GROUP BY t_id; 


-- Question 5
-- Counts how much of the stock is sold
CREATE VIEW StockSold
AS SELECT name, COUNT(name) "amount_sold"
FROM ItemsInTransactions
GROUP BY name;

-- Displays how much stock is left
CREATE VIEW StockLeft
AS SELECT name, (amount - amount_sold) "stock_left"
FROM Stock NATURAL JOIN StockSold
ORDER BY name;


-- Question 6
-- Returns with who's an employee or not -> 1 = employee
CREATE VIEW EmployeeCheck 
AS SELECT Customers.c_id, Customers.first_name, Customers.last_name, Customers.birthday, IF(Employees.first_name OR Employees.last_name OR Employees.birthday IS NOT NULL,1,0) "is_employee" -- If not null -> 1
FROM Customers LEFT OUTER JOIN Employees -- Data in employees table who does not match will be NULL
ON (Customers.first_name = Employees.first_name AND Customers.last_name = Employees.last_name AND Customers.birthday = Employees.birthday)
ORDER BY Customers.c_id;

 -- Counts how many times each customer did a transaction
CREATE VIEW CustomerPurchases
AS SELECT first_name, last_name, birthday, c_id, COUNT(*) "number_of_transactions" 
FROM Transactions NATURAL JOIN Customers
WHERE c_id and date BETWEEN "2025-08-01" AND "2025-08-31" -- 2025 August
GROUP BY c_id
ORDER BY c_id;

-- Combines everything together, and will be the final output
CREATE VIEW PrizeDraw
AS SELECT c_id, number_of_transactions, is_employee
FROM EmployeeCheck NATURAL JOIN CustomerPurchases
ORDER BY is_employee, number_of_transactions, c_id;


-- Question 7
-- Will get the item type from TypesInDeals and Stock
CREATE VIEW ItemTypes
AS SELECT t_id, type, name "Name", cost
FROM ItemsInTransactions NATURAL JOIN Stock -- Joins via name (common in both)
WHERE type IS NOT NULL -- Exludes null types
ORDER BY t_id, type;

-- Creates the final table using a self-join with itself
CREATE VIEW NumberedItemsInTransactions
AS SELECT IT1.t_id, IT1.type, IT1.Name, count(IT2.type) + 1 "cheapest" -- Count how many are cheaper than itself, +1 to prevent 0s
FROM ItemTypes AS IT1 LEFT JOIN ItemTypes AS IT2 -- Preform a self-join
ON (IT2.t_id = IT1.t_id AND IT2.type = IT1.type AND IT2.cost < IT1.cost) -- IT2.cost < IT1.cost will actually make sure only cheapepr values are accounted for
GROUP BY IT1.t_id, IT1.type, IT1.name
ORDER BY t_id, type, cheapest;
