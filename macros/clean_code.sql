{% macro clean_code(column)%}
upper(trim({{column}}))
{%-endmacro%}