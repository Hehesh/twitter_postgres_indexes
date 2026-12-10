SELECT tag, count(*) AS count
FROM (
    SELECT DISTINCT
        data->>'id' AS id_tweets,
        '#' || (h->>'text') AS tag
    FROM tweets_jsonb
    CROSS JOIN LATERAL jsonb_array_elements(
        COALESCE(data->'entities'->'hashtags', '[]'::jsonb)
        ||
        COALESCE(data->'extended_tweet'->'entities'->'hashtags', '[]'::jsonb)
    ) AS h
    WHERE (
        COALESCE(data->'entities'->'hashtags', '[]'::jsonb)
        ||
        COALESCE(data->'extended_tweet'->'entities'->'hashtags', '[]'::jsonb)
    ) @> '[{"text":"coronavirus"}]'::jsonb
) AS t
GROUP BY tag
ORDER BY count DESC, tag
LIMIT 1000;
