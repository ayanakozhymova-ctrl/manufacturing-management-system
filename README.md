[README.md](https://github.com/user-attachments/files/35862012/README.md)
# Manufacturing Management System

SQL және деректер қорын басқару пәнінің қорытынды жобасы (Case 23).
Өндірістік кәсіпорынның реляциялық деректер қоры: өнім рецептурасы (BOM), өндіріс тапсырыстары, шикізат шығыны, сапа бақылауы, қойма және сатып алу.

## Құрылым
```
├── docs/            бизнес-сценарий, кестелер сөздігі, ERD, қорытынды есеп
├── database/        01_create_tables.sql, 02_insert_data.sql, 03_constraints.sql
├── queries/         01–06 SQL сұраныстары
├── results/         сұраныс нәтижелерінің скриншоттары, талдау қорытындысы
└── presentation/    жобаны қорғау презентациясы
```

## Іске қосу (PostgreSQL, pgAdmin 4)
1. pgAdmin-де `manufacturing_db` атты база жасаңыз.
2. Осы базаның Query Tool-ында `database/` ішіндегі файлдарды ретімен орындаңыз: `01_create_tables.sql` → `02_insert_data.sql` → `03_constraints.sql`.
3. Тексеру: `SELECT COUNT(*) FROM production_orders;` нәтижесі 400 болуы керек.
4. `queries/` файлдарын ретімен орындаңыз. `05_case_update_delete.sql` деректерді өзгертеді, сондықтан оны `06_business_analysis.sql` файлынан кейін орындаңыз.

## Деректер қорының көлемі
20 кесте, шамамен 6 500 жазба: 400 өндіріс тапсырысы, 1 372 шикізат шығыны, 658 өндіріс нәтижесі, 1 756 қойма қозғалысы және т.б.
