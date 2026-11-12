
{% macro generate_record_hash(field_list) %}

    SHA2(
        CONCAT(
            {% for field in field_list %}
                IFF(
                    {{ field }} IS NULL,
                    'N;',
                    CONCAT(
                        'V',
                        LENGTH(TO_VARCHAR({{ field }}))::VARCHAR,
                        ':',
                        TO_VARCHAR({{ field }}),
                        ';'
                    )
                )
                {% if not loop.last %},{% endif %}
            {% endfor %}
        ),
        256
    )

{% endmacro %}
