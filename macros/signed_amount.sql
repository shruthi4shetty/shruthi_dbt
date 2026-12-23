{% macro signed_amount(amount, dr_cr) -%}
    case when {{ dr_cr }} = 'DR' then -abs({{ amount }}) else abs({{ amount }}) end
{%- endmacro %}
 