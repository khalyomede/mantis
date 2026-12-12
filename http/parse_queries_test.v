module http

fn test_parse_queries_decodes_url_encoded_keys_and_values() {
    queries := parse_queries("/search?q=hello%20world&lang=fr")

    assert queries["q"] == "hello world"
    assert queries["lang"] == "fr"
}

fn test_parse_queries_decodes_plus_sign_as_space() {
    queries := parse_queries("/search?q=hello+world")

    assert queries["q"] == "hello world"
}

fn test_parse_queries_preserves_equals_signs_in_values() {
    queries := parse_queries("/login?redirect=/dashboard%3Ftab%3D1&token=a=b")

    assert queries["redirect"] == "/dashboard?tab=1"
    assert queries["token"] == "a=b"
}

fn test_parse_queries_handles_keys_without_values() {
    queries := parse_queries("/list?page=2&draft")

    assert queries["page"] == "2"
    assert queries["draft"] == ""
}

fn test_parse_queries_ignores_empty_parts() {
    queries := parse_queries("/list?&&page=2&")

    assert queries.len == 1
    assert queries["page"] == "2"
}

fn test_parse_queries_returns_empty_map_without_query_string() {
    queries := parse_queries("/list")

    assert queries.len == 0
}
