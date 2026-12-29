import csv
import re
from pathlib import Path

# Створення папки для CSV-файлів
Path("import").mkdir(exist_ok=True)


# movies.dat: MovieID::Title::Genres
with (
    open("movies.dat", encoding="latin-1") as f_in,
    open("import/movies.csv", "w", newline="", encoding="utf-8") as f_out,
):
    writer = csv.writer(f_out)
    writer.writerow(["movieId", "title", "year", "genres"])

    for line in f_in:
        movie_id, title, genres = line.strip().split("::")

        # Виділення року випуску з назви фільму
        match = re.search(r"\((\d{4})\)$", title)

        if match:
            year = int(match.group(1))
            title = title[: match.start()].strip()
        else:
            year = ""

        writer.writerow([movie_id, title, year, genres])

print("movies.csv created successfully.")


# ratings.dat: UserID::MovieID::Rating::Timestamp
with (
    open("ratings.dat", encoding="latin-1") as f_in,
    open("import/ratings.csv", "w", newline="", encoding="utf-8") as f_out,
):
    writer = csv.writer(f_out)
    writer.writerow(["userId", "movieId", "rating", "timestamp"])

    for line in f_in:
        parts = line.strip().split("::")
        writer.writerow(parts)

print("ratings.csv created successfully.")


# users.dat: UserID::Gender::Age::Occupation::Zip
with (
    open("users.dat", encoding="latin-1") as f_in,
    open("import/users.csv", "w", newline="", encoding="utf-8") as f_out,
):
    writer = csv.writer(f_out)
    writer.writerow(["userId", "gender", "age", "occupation", "zipCode"])

    for line in f_in:
        parts = line.strip().split("::")
        writer.writerow(parts)

print("users.csv created successfully.")

print("All files converted successfully.")
