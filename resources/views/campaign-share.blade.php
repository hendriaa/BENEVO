<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>{{ $campaign['title'] }} - Benevo</title>
    <style>
        body {
            margin: 0;
            font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif;
            background: #FBF9FD;
            color: #26183B;
        }
        .header {
            background: #FFFFFF;
            border-bottom: 1px solid #EFEAF7;
            padding: 14px 20px;
            font-weight: 800;
            font-size: 18px;
            color: #4A267B;
        }
        .header span { color: #EAB308; }
        .container {
            max-width: 560px;
            margin: 0 auto;
            background: #FFFFFF;
            min-height: calc(100vh - 53px);
        }
        .hero {
            width: 100%;
            height: 240px;
            object-fit: cover;
            background: #DED2EE;
            display: block;
        }
        .content { padding: 20px; }
        .badge {
            display: inline-block;
            background: #EFE5FF;
            color: #5D3A9E;
            font-size: 12px;
            font-weight: 700;
            padding: 4px 10px;
            border-radius: 999px;
            margin-bottom: 10px;
        }
        h1 {
            margin: 0 0 12px;
            font-size: 20px;
            line-height: 1.35;
            font-weight: 800;
        }
        .amount {
            font-size: 15px;
            font-weight: 800;
            color: #6B42A3;
            margin-bottom: 8px;
        }
        .progress-track {
            height: 8px;
            background: #EFEAF7;
            border-radius: 999px;
            overflow: hidden;
            margin-bottom: 16px;
        }
        .progress-fill {
            height: 100%;
            background: #6B42A3;
        }
        .meta {
            display: flex;
            justify-content: space-between;
            font-size: 13px;
            color: #6E677D;
            padding: 12px 0;
            border-top: 1px solid #F1ECF8;
            border-bottom: 1px solid #F1ECF8;
            margin-bottom: 16px;
        }
        .story {
            font-size: 14px;
            line-height: 1.6;
            color: #423753;
            white-space: pre-line;
            margin-bottom: 24px;
        }
        .cta {
            display: block;
            text-align: center;
            background: #4A267B;
            color: #FFFFFF;
            text-decoration: none;
            font-weight: 700;
            font-size: 14px;
            padding: 14px 16px;
            border-radius: 12px;
        }
    </style>
</head>
<body>
    <div class="header">Benevo<span>&bull;</span></div>
    <div class="container">
        @if(!empty($campaign['cover_image_url']))
            <img class="hero" src="{{ $campaign['cover_image_url'] }}" alt="{{ $campaign['title'] }}">
        @endif
        <div class="content">
            @if(!empty($campaign['category']['category_name']))
                <div class="badge">{{ $campaign['category']['category_name'] }}</div>
            @endif
            <h1>{{ $campaign['title'] }}</h1>
            <div class="amount">
                RP {{ number_format($campaign['dana_terkumpul'], 0, ',', '.') }} / {{ number_format($campaign['target_amount'], 0, ',', '.') }}
            </div>
            <div class="progress-track">
                <div class="progress-fill" style="width: {{ $campaign['persentase'] }}%;"></div>
            </div>
            <div class="meta">
                <span>Penggalang: <strong>{{ $campaign['penggalang'] ?? 'Benevo' }}</strong></span>
                <span><strong>{{ $campaign['jumlah_donatur'] }}</strong> Donasi</span>
            </div>
            <div class="story">{{ $campaign['description'] }}</div>
            <a class="cta" href="{{ $appLink }}">Buka di Aplikasi Benevo</a>
        </div>
    </div>
</body>
</html>
