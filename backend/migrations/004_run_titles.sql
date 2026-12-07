ALTER TABLE runs ADD COLUMN title TEXT CHECK (title IS NULL OR char_length(title) BETWEEN 1 AND 80);
