USE ecommerce

DROP TEMPORARY TABLE IF EXISTS temp_product_images;

CREATE TEMPORARY TABLE temp_product_images (
    id INT AUTO_INCREMENT PRIMARY KEY,
    image_url VARCHAR(255) NOT NULL
);

INSERT INTO
    temp_product_images (image_url)
VALUES (
        'https://plus.unsplash.com/premium_photo-1675896084254-dcb626387e1e?w=500&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8MXx8cHJvZHVjdG9zfGVufDB8MnwwfHx8MA%3D%3D'
    ),
    (
        'https://images.unsplash.com/photo-1572635196237-14b3f281503f?w=500&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8Mnx8cHJvZHVjdG9zfGVufDB8MnwwfHx8MA%3D%3D'
    ),
    (
        'https://plus.unsplash.com/premium_photo-1719289799337-9cb436447965?w=500&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8NXx8cHJvZHVjdG9zfGVufDB8MnwwfHx8MA%3D%3D'
    ),
    (
        'https://images.unsplash.com/photo-1543163521-1bf539c55dd2?w=500&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8Nnx8cHJvZHVjdG9zfGVufDB8MnwwfHx8MA%3D%3D'
    ),
    (
        'https://plus.unsplash.com/premium_photo-1682632321362-42e1f0a4dce9?w=500&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8OXx8cHJvZHVjdG9zfGVufDB8MnwwfHx8MA%3D%3D'
    ),
    (
        'https://images.unsplash.com/photo-1629198735660-e39ea93f5c18?w=500&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8MTB8fHByb2R1Y3Rvc3xlbnwwfDJ8MHx8fDA%3D'
    ),
    (
        'https://images.unsplash.com/photo-1605034313761-73ea4a0cfbf3?w=500&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8MTJ8fHByb2R1Y3Rvc3xlbnwwfDJ8MHx8fDA%3D'
    ),
    (
        'https://images.unsplash.com/photo-1629198726018-604230bdb091?w=500&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8MTR8fHByb2R1Y3Rvc3xlbnwwfDJ8MHx8fDA%3D'
    ),
    (
        'https://images.unsplash.com/photo-1570569962804-5377da5be035?w=500&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8MjB8fHByb2R1Y3Rvc3xlbnwwfDJ8MHx8fDA%3D'
    ),
    (
        'https://images.unsplash.com/photo-1608248597279-f99d160bfcbc?w=500&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8MTl8fHByb2R1Y3Rvc3xlbnwwfDJ8MHx8fDA%3D'
    ),
    (
        'https://images.unsplash.com/photo-1618331755914-6397194df631?w=500&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8Mjh8fHByb2R1Y3Rvc3xlbnwwfDJ8MHx8fDA%3D'
    ),
    (
        'https://images.unsplash.com/photo-1670201202773-2f2904f17725?w=500&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8MjZ8fHByb2R1Y3Rvc3xlbnwwfDJ8MHx8fDA%3D'
    ),
    (
        'https://plus.unsplash.com/premium_photo-1675896084211-d55629d2f735?w=500&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8Mjl8fHByb2R1Y3Rvc3xlbnwwfDJ8MHx8fDA%3D'
    ),
    (
        'https://plus.unsplash.com/premium_photo-1675896085348-2340dc783046?w=500&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8MzN8fHByb2R1Y3Rvc3xlbnwwfDJ8MHx8fDA%3D'
    ),
    (
        'https://images.unsplash.com/photo-1693763825095-248bf668e3f3?w=500&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8NTF8fHByb2R1Y3Rvc3xlbnwwfDJ8MHx8fDA%3D'
    ),
    (
        'https://plus.unsplash.com/premium_photo-1677194291729-2c59f3f353b6?w=500&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8NjV8fHByb2R1Y3Rvc3xlbnwwfDJ8MHx8fDA%3D'
    ),
    (
        'https://plus.unsplash.com/premium_photo-1670983858433-8ef0f54f0c71?w=500&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8NzN8fHByb2R1Y3Rvc3xlbnwwfDJ8MHx8fDA%3D'
    ),
    (
        'https://images.unsplash.com/photo-1648688135643-2716ec8f4b24?w=500&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8Nzh8fHByb2R1Y3Rvc3xlbnwwfDJ8MHx8fDA%3D'
    ),
    (
        'https://images.unsplash.com/photo-1661450159193-633134194753?w=500&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8OTJ8fHByb2R1Y3Rvc3xlbnwwfDJ8MHx8fDA%3D'
    );

SELECT * FROM temp_product_images

SET @image_count = ( SELECT COUNT(*) FROM temp_product_images );

UPDATE products p
JOIN (
    SELECT id, FLOOR(
            1 + RAND(id + UNIX_TIMESTAMP()) * @image_count
        ) AS random_image_id
    FROM (
            SELECT id
            FROM products
            ORDER BY id ASC
            LIMIT 1000
        ) AS limited_products
) AS r ON r.id = p.id
JOIN temp_product_images img ON img.id = r.random_image_id
SET
    p.image = img.image_url,
    p.updated_at = NOW();