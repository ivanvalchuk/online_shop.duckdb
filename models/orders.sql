{% set payment_methods = ['credit_card', 'coupon', 'bank_transfer', 'gift_card'] %}

with orders as (

    select * from {{ ref('stg_orders') }}

),

payments as (

    select * from {{ ref('stg_payments') }}

),

order_payments as (

    select
        order_id,

        {% for payment_method in payment_methods -%}
        sum(case when payment_method = '{{ payment_method }}' then amount else 0 end) as {{ payment_method }}_amount,
        {% endfor -%}

        sum(amount) as amount

    from payments
    group by order_id

),

final as (

    select
        o.order_id,
        o.customer_id,
        o.order_date,
        o.status,

        {% for payment_method in payment_methods -%}

        p.{{ payment_method }}_amount,

        {% endfor -%}

        p.amount as total_amount

    from orders o


    left join order_payments p
        on o.order_id = p.order_id

)

select * from final
