"""Store one keyed phrase per line and retain the existing LANG and T APIs."""


def anchored(codes, text, builder, *bounds, numbered=True):
    columns = {code: [] for code in codes}
    expected = {}
    for i, line in enumerate(text.strip('\n').splitlines(), 1):
        key, sep, values = line.partition('=')
        if not sep or not key or key in expected:
            raise ValueError(f'Missing or duplicate English phrase at row {i}')
        cells = values.split('|')
        if len(cells) != len(columns) or any(v != v.strip() for v in cells):
            raise ValueError(f'Invalid translation fields at row {i}')
        expected[key] = values
        for code, cell in zip(columns, cells):
            prefix = f'{i:03d} ' if numbered else ''
            columns[code].append((prefix + cell).rstrip())
    lang = {code: '\n'.join(rows) for code, rows in columns.items()}
    table = builder(lang, *bounds)
    actual = [line.split('=', 1) for block in table.values() for line in block.splitlines()]
    if len(actual) != len(expected) or dict(actual) != expected:
        raise ValueError('Seed order changed. Match the English phrases before rebuilding.')
    return lang, table
