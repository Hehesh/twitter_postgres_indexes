CREATE INDEX IF NOT EXISTS tweets_jsonb_hashtags_idx
    ON tweets_jsonb
    USING gin (
        (
            COALESCE(
                data->'entities'->'hashtags',
                '[]'::jsonb
            )
            ||
            COALESCE(
                data->'extended_tweet'->'entities'->'hashtags',
                '[]'::jsonb
            )
        ) jsonb_path_ops
    );

CREATE INDEX IF NOT EXISTS tweets_jsonb_text_search_idx
    ON tweets_jsonb
    USING gin (
        to_tsvector(
            'english',
            COALESCE(
                data->'extended_tweet'->>'full_text',
                data->>'text'
            )
        )
    );
