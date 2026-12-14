"""Import the supplied, unmodified MySQL dump (including binary literals)."""
from hashlib import sha256
from pathlib import Path

DUMP_SHA256 = "5352d08ef924e463a9cf75ee6a4ffaee7f1f1bd2ec4c28d14ffaf7593df87e4d"


def dump_statements(path):
    # The supplied mysqldump has one statement per line, except CREATE TABLE.
    # Only accept the original file; this is not a general-purpose SQL parser.
    # Read bytes because the dump includes binary geometry and image literals.
    data = Path(path).read_bytes()
    if sha256(data).hexdigest() != DUMP_SHA256:
        raise ValueError('fileDB.sql is not the original project dump.')
    statements = []
    pending = bytearray()
    for line in data.split(b'\n'):
        if not pending and (not line.strip() or line.startswith(b'--')):
            continue
        pending.extend(line + b'\n')
        if line.rstrip().endswith(b';'):
            statements.append(bytes(pending))
            pending.clear()
    if pending or len(statements) != 180:
        raise ValueError('Unexpected dump structure.')
    return statements


def import_source(engine, path):
    # One dedicated MySQL session: the dump manages its own session settings.
    # PyMySQL accepts bytes in cursor.execute; never decode the binary literals.
    statements = dump_statements(path)
    raw = engine.raw_connection()
    try:
        with raw.cursor() as cursor:
            cursor.execute('SELECT DATABASE()')
            if cursor.fetchone()[0] != 'sakila_oltp':
                raise RuntimeError('Import is restricted to sakila_oltp.')
            cursor.execute('SELECT @@max_allowed_packet')
            if cursor.fetchone()[0] <= max(map(len, statements)) + 1024:
                raise RuntimeError('Increase MySQL max_allowed_packet before importing.')
            for i, statement in enumerate(statements, 1):
                try:
                    cursor.execute(statement)
                except Exception as exc:
                    raise RuntimeError(f'Source import failed at statement {i}; the source may be partially restored. Fix the error and rerun the import.') from exc
        raw.commit()
    except BaseException:
        # A failed restore can leave session settings or table locks changed.
        raw.invalidate()
        raise
    finally:
        raw.close()
    return len(statements)
