
{% macro generate_surrogate_key(field_list) %}

    MD5(
        CONCAT(
            {% for field in field_list %}
                COALESCE(CAST({{ field }} AS VARCHAR), '_NULL_')
                {% if not loop.last %}
                    || '-'
                {% endif %}
            {% endfor %}
        )
    )

{% endmacro %}
