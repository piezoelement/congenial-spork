CREATE OR REPLACE FUNCTION normalize_snils(snils TEXT)
RETURNS TEXT
LANGUAGE plpgsql
IMMUTABLE
STRICT
AS $$
DECLARE
    cleaned TEXT;
BEGIN
    cleaned := regexp_replace(snils, '[^0-9]', '', 'g');

    IF length(cleaned) != 11 THEN
        RETURN NULL;
    END IF;

    IF cleaned ~ '^\d{11}$' THEN
        RETURN cleaned;
    ELSE
        RETURN NULL;
    END IF;
END;
$$;

CREATE OR REPLACE FUNCTION validate_snils(snils TEXT)
RETURNS BOOLEAN
LANGUAGE plpgsql
IMMUTABLE
STRICT
AS $$
DECLARE
    clean_snils TEXT;
    digits_part TEXT;
    provided_check TEXT;
    sum_val INT := 0;
    position INT;
    remainder INT;
    calculated_check INT;
    nine_digit_num BIGINT;
BEGIN
    clean_snils := normalize_snils(snils);

    IF clean_snils IS NULL THEN
        RETURN FALSE;
    END IF;

    digits_part := substring(clean_snils, 1, 9);
    provided_check := substring(clean_snils, 10, 2);
    nine_digit_num := digits_part::BIGINT;

    IF nine_digit_num <= 1001998 THEN
        RETURN TRUE;
    END IF;

    position := 9;
    FOR i IN 1..9 LOOP
        sum_val := sum_val + (substring(digits_part, i, 1)::INT * position);
        position := position - 1;
    END LOOP;

    remainder := sum_val % 101;

    IF remainder = 100 THEN
        calculated_check := 0;
    ELSIF remainder = 0 AND sum_val = 101 THEN
        calculated_check := 0;
    ELSE
        calculated_check := remainder;
    END IF;

    RETURN calculated_check = provided_check::INT;
END;
$$;

