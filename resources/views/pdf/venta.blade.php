<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Venta #{{ $venta->id }}</title>
    <style>
        body { font-family: DejaVu Sans, sans-serif; }
        table { width: 100%; border-collapse: collapse; margin-top: 10px; }
        th, td { border: 1px solid #000; padding: 5px; text-align: left; }
    </style>
</head>
<body>
    <h2>Detalle de Venta #{{ $venta->id }}</h2>
    <p><strong>Cliente:</strong> {{ $venta->customer->name }}</p>
    <p><strong>Fecha:</strong> {{ $venta->sale_date }}</p>
    <p><strong>Documento:</strong> {{ $venta->tipodocumento->name ?? '-' }}</p>

    <table>
        <thead>
            <tr>
                <th>Producto</th>
                <th>Cantidad</th>
                <th>Precio Unitario</th>
                <th>Subtotal</th>
            </tr>
        </thead>
        <tbody>
            @foreach($venta->details as $detail)
                <tr>
                    <td>{{ $detail->product->name }}</td>
                    <td>{{ $detail->quantity }}</td>
                    <td>S/. {{ number_format($detail->unit_price, 2) }}</td>
                    <td>S/. {{ number_format($detail->subtotal, 2) }}</td>
                </tr>
            @endforeach
        </tbody>
    </table>

    <h3>Total: S/. {{ number_format($venta->total, 2) }}</h3>

    <div style="margin-top:20px;">
        <img src="data:image/svg+xml;base64,{{ $qrBase64 }}" width="120" alt="QR Venta">
    </div>
</body>
</html>
