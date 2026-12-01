-- 1. Выбрать номера выпускающих кафедр, в названии которых встречается слово «математика»
SELECT "Department_id"
FROM public."Departments"
WHERE "Is_graduating" = true
  AND "Department_name" ILIKE '%математика%';

-- 2. Выбрать всех преподавателей, работающих на 15 кафедре, у которых отсутствует контактный телефон
SELECT *
FROM public."Teachers"
WHERE "Department_id" = 15
  AND ("Contact_phone" IS NULL OR TRIM("Contact_phone") = '');

-- 3. Создать таблицу, содержащую данные 1 запроса и фамилии преподавателей, работающих на данных кафедрах
DROP TABLE IF EXISTS public."Graduating_Math_Teachers";

SELECT 
    d."Department_id",
    d."Faculty_id",
    d."Department_name",
    d."Is_graduating",
    d."Website",
    d."Phone",
    t."Teachers_id",
    t."Last_name",
    t."First_name",
    t."Middle_name"
INTO public."Graduating_Math_Teachers"
FROM public."Departments" d
JOIN public."Teachers" t ON d."Department_id" = t."Department_id"
WHERE d."Is_graduating" = true
  AND d."Department_name" ILIKE '%математика%';

-- Проверка таблицы после 3 запроса:
SELECT * FROM public."Graduating_Math_Teachers";

-- 4. В созданную таблицу добавить преподавателей, у которых фамилия, имя и отчество начинаются на одну букву
INSERT INTO public."Graduating_Math_Teachers" (
    "Department_id",
    "Faculty_id",
    "Department_name",
    "Is_graduating",
    "Website",
    "Phone",
    "Teachers_id",
    "Last_name",
    "First_name",
    "Middle_name"
)
SELECT 
    d."Department_id",
    d."Faculty_id",
    d."Department_name",
    d."Is_graduating",
    d."Website",
    d."Phone",
    t."Teachers_id",
    t."Last_name",
    t."First_name",
    t."Middle_name"
FROM public."Teachers" t
JOIN public."Departments" d ON t."Department_id" = d."Department_id"
WHERE t."Middle_name" IS NOT NULL
  AND LEFT(LOWER(t."Last_name"), 1) = LEFT(LOWER(t."First_name"), 1)
  AND LEFT(LOWER(t."Last_name"), 1) = LEFT(LOWER(t."Middle_name"), 1)
  AND NOT EXISTS (
      SELECT 1 
      FROM public."Graduating_Math_Teachers" gmt 
      WHERE gmt."Teachers_id" = t."Teachers_id"
  );

-- Проверка таблицы после 4 запроса:
SELECT * FROM public."Graduating_Math_Teachers";

-- 5. В созданной таблице все кафедры с четными номерами назвать «прикладная математика и информатика»
UPDATE public."Graduating_Math_Teachers"
SET "Department_name" = 'прикладная математика и информатика'
WHERE "Department_id" % 2 = 0;

-- Проверка таблицы после 5 запроса:
SELECT * FROM public."Graduating_Math_Teachers";

-- 6. Удалить из созданной таблицы все кафедры, название которых содержит больше четырех слов
DELETE FROM public."Graduating_Math_Teachers"
WHERE array_length(regexp_split_to_array(TRIM("Department_name"), '\s+'), 1) > 4;

-- Проверка таблицы после 6 запроса:
SELECT * FROM public."Graduating_Math_Teachers";

-- 7. Посчитать сколько преподавателей работает на выпускающих кафедрах каждого факультета
SELECT 
    d."Faculty_id",
    COUNT(t."Teachers_id") AS teachers_count
FROM public."Departments" d
LEFT JOIN public."Teachers" t ON d."Department_id" = t."Department_id"
WHERE d."Is_graduating" = true
GROUP BY d."Faculty_id";