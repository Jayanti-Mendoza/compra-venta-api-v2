<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <title>{{ $title ?? 'Resultado del pago' }}</title>
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <style>
        * {
            box-sizing: border-box;
        }

        body {
            margin: 0;
            font-family: Arial, Helvetica, sans-serif;
            background: #f4f6f9;
            color: #1f2937;
            min-height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
            padding: 24px;
        }

        .card {
            width: 100%;
            max-width: 520px;
            background: #ffffff;
            border-radius: 22px;
            padding: 34px 28px;
            text-align: center;
            box-shadow: 0 18px 45px rgba(15, 23, 42, 0.14);
        }

        .icon {
            width: 82px;
            height: 82px;
            margin: 0 auto 22px;
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 42px;
            font-weight: bold;
        }

        .success {
            background: #dcfce7;
            color: #16a34a;
        }

        .cancel {
            background: #fef3c7;
            color: #d97706;
        }

        .error {
            background: #fee2e2;
            color: #dc2626;
        }

        h1 {
            margin: 0 0 12px;
            font-size: 26px;
        }

        p {
            margin: 0;
            line-height: 1.6;
            color: #4b5563;
            font-size: 16px;
        }

        .info {
            margin-top: 24px;
            background: #f9fafb;
            border-radius: 16px;
            padding: 16px;
            text-align: left;
            font-size: 14px;
            color: #374151;
        }

        .info div {
            margin-bottom: 8px;
        }

        .info div:last-child {
            margin-bottom: 0;
        }

        .actions {
            margin-top: 28px;
            display: flex;
            gap: 12px;
            justify-content: center;
            flex-wrap: wrap;
        }

        button {
            border: none;
            border-radius: 12px;
            padding: 13px 18px;
            cursor: pointer;
            font-weight: bold;
            font-size: 15px;
            background: #111827;
            color: #ffffff;
        }

        .hint {
            margin-top: 18px;
            font-size: 13px;
            color: #6b7280;
        }
    </style>
</head>
<body>

@php
    $icon = '!';
    $iconClass = 'error';

    if ($status === 'success') {
        $icon = '✓';
        $iconClass = 'success';
    }

    if ($status === 'cancel') {
        $icon = '!';
        $iconClass = 'cancel';
    }
@endphp

<div class="card">
    <div class="icon {{ $iconClass }}">
        {{ $icon }}
    </div>

    <h1>{{ $title }}</h1>

    <p>{{ $message }}</p>

    @if($order)
        <div class="info">
            <div><strong>Orden:</strong> #{{ $order->id }}</div>
            <div><strong>Estado:</strong> {{ strtoupper($order->status) }}</div>
            <div><strong>Total:</strong> {{ number_format((float) $order->total_price, 2) }}</div>
        </div>
    @endif

    @if($paypalOrderId)
        <div class="info">
            <div><strong>Orden PayPal:</strong> {{ $paypalOrderId }}</div>

            @if($captureId)
                <div><strong>Captura:</strong> {{ $captureId }}</div>
            @endif
        </div>
    @endif

    <div class="actions">
        <button onclick="window.close()">Cerrar esta pestaña</button>
    </div>

    <div class="hint">
        Si la pestaña no se cierra automáticamente, vuelve manualmente a la app.
    </div>
</div>

</body>
</html>
