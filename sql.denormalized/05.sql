SELECT tag, count(*) AS count
FROM (
    SELECT DISTINCT
        data->>'id' AS id_tweets,
        tags.tag
    FROM tweets_jsonb
    CROSS JOIN LATERAL (
        SELECT '#' || (h->>'text') AS tag
        FROM jsonb_array_elements(
            COALESCE(data->'entities'->'hashtags', '[]'::jsonb)
            ||
            COALESCE(data->'extended_tweet'->'entities'->'hashtags', '[]'::jsonb)
        ) AS h

        UNION ALL

        SELECT '$' || (s->>'text') AS tag
        FROM jsonb_array_elements(
            COALESCE(data->'entities'->'symbols', '[]'::jsonb)
            ||
            COALESCE(data->'extended_tweet'->'entities'->'symbols', '[]'::jsonb)
        ) AS s
    ) AS tags
    WHERE to_tsvector(
        'english',
        COALESCE(
            data->'extended_tweet'->>'full_text',
            data->>'text'
        )
    ) @@ to_tsquery('english', 'coronavirus')
    AND data->>'lang' = 'en'
) AS t
GROUP BY tag
ORDER BY count DESC, tag
LIMIT 1000;
