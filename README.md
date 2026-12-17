# Netflix Dataset Analysis Using SQL

This project uses PostgreSQL to explore a Netflix catalog dataset containing movies and TV shows. It analyzes which ratings occur most often for each content type and identifies titles added within a rolling five-year window.

## Tools

- **PostgreSQL** for storing and querying the dataset
- **pgAdmin** for importing the CSV and running SQL queries
- **GitHub** for sharing the project

## Dataset

Each row represents a movie or TV show. The `netflix` table contains the following fields.

| Field | Description |
|---|---|
| `show_id` | Title identifier |
| `type` | Movie or TV Show |
| `title` | Name of the movie or TV show |
| `director`, `casts` | Director and cast information |
| `country` | Country information associated with the title |
| `date_added` | Date the title was added to Netflix, stored as text |
| `release_year` | Original release year |
| `rating` | Content rating, such as `TV-MA` or `PG-13` |
| `duration` | Runtime for movies or number of seasons for TV shows |
| `listed_in` | Genres or categories |
| `description` | Short description of the title |

**Dataset source:** [Netflix Movies and TV Shows by Shivam Bansal on Kaggle](https://www.kaggle.com/datasets/shivamb/netflix-shows)
Download `netflix_titles.csv` from Kaggle and import it into the PostgreSQL `netflix` table.

## Example Queries

### 1. Find the most common rating for movies and TV shows

This query counts titles for each combination of content type and rating. `RANK()` ranks the counts separately for Movies and TV Shows. Filtering for `ranking = 1` returns the most common rating for each type, including ties.

```sql
SELECT type, rating, title_count
FROM (
    SELECT
        type,
        rating,
        COUNT(*) AS title_count,
        RANK() OVER (
            PARTITION BY type
            ORDER BY COUNT(*) DESC
        ) AS ranking
    FROM netflix
    WHERE rating IS NOT NULL
    GROUP BY type, rating
) AS rating_counts
WHERE ranking = 1;
```

### 2. Find content added in the last five years

`TO_DATE()` converts text such as `September 25, 2021` into a date. The query uses `CURRENT_DATE`, so the five-year window moves each time the query runs. Both the cutoff date and today are included.

```sql
SELECT *
FROM netflix
WHERE TO_DATE(TRIM(date_added), 'Month DD, YYYY')
      BETWEEN CURRENT_DATE - INTERVAL '5 years' AND CURRENT_DATE;
```

## How to Run

1. Create a PostgreSQL database and open its Query Tool in pgAdmin.
2. Run the project's `CREATE TABLE` statement to create the `netflix` table.
3. Import the Netflix dataset CSV into the table. Enable the **Header** option if the first row contains column names, and check that the CSV columns match the table's column order.
4. Verify the import with `SELECT COUNT(*) FROM netflix;`.
5. Run the analysis queries in the Query Tool.

## SQL Concepts Practiced

- Grouping and counting records with `GROUP BY` and `COUNT()`
- Ranking groups with `RANK()` and `PARTITION BY`
- Filtering ranked results with a subquery
- Converting text to dates with `TO_DATE()` and calculating date ranges with `INTERVAL`

## Author

Sanket Ghosh
