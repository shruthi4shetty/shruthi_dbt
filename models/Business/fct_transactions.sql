{#
  incremental_strategy: append | merge | delete+insert | insert_overwrite | microbatch
  on_schema_change:     ignore | fail | append_new_columns | sync_all_columns
#}
{{ config(
    materialized='incremental',
    unique_key='txn_id',
    incremental_strategy='delete+insert',
    on_schema_change='fail'
) }}
 
select * from {{ ref('int_transactions_enriched') }}
 
{% if is_incremental() %}
  -- look back a few days to catch late-arriving rows
  where loaded_at > (
      select {{ dbt.dateadd('day', -var('late_arriving_days', 3), 'max(loaded_at)') }}
      from {{ this }}
  )
{% endif %}