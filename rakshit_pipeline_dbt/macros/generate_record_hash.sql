
{% macro generate_record_hash(field_list) %}

    SHA2(
        TO_JSON(
            ARRAY_CONSTRUCT_KEEP_NULL(
                {% for field in field_list %}
                    {{ field }}
                    {% if not loop.last %},{% endif %}
                {% endfor %}
            )
        ),
        256
    )

{% endmacro %}
