CREATE OR REPLACE FUNCTION test_snils_validation()
RETURNS TABLE(
    test_case TEXT,
    input_snils TEXT,
    expected BOOLEAN,
    actual BOOLEAN,
    passed BOOLEAN
)
LANGUAGE plpgsql
AS $$
BEGIN
    RETURN QUERY
    WITH test_data AS (
        SELECT 'Пример из документа' as test_case, '112-233-445 95' as snils, TRUE as expected
        UNION ALL
        SELECT 'Неверное КЧ', '112-233-445 00', FALSE
        UNION ALL
        SELECT 'Меньше порога', '001-001-998 12', TRUE
        UNION ALL
        SELECT 'Без дефисов', '11223344595', TRUE
        UNION ALL
        SELECT 'С пробелами', '112 233 445 95', TRUE
        UNION ALL
        SELECT 'Смешанный формат', '112-233 445 95', TRUE
        UNION ALL
        SELECT 'КЧ = 00 (остаток 100)', '08765430300', TRUE
        UNION ALL
        SELECT 'Неверная длина', '12345', FALSE
        UNION ALL
        SELECT 'Слишком длинный', '112233445951', FALSE
        UNION ALL
        SELECT 'С буквами', '112-233-445 AB', FALSE
    )
    SELECT
        td.test_case,
        td.snils,
        td.expected,
        validate_snils(td.snils),
        validate_snils(td.snils) = td.expected
    FROM test_data td;
END;
$$;

SELECT * FROM test_snils_validation();
