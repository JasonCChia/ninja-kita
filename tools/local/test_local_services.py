import sqlite3
import unittest
from local_services import credit_wallet, MAX_PENDING, topup_page


class Cursor:
    def __init__(self, db):
        self.cursor = db.cursor()

    def __enter__(self):
        return self

    def __exit__(self, *args):
        self.cursor.close()

    def execute(self, sql, args=()):
        self.cursor.execute(sql.replace('%s', '?').replace(' FOR UPDATE', ''), args)

    def fetchone(self):
        return self.cursor.fetchone()


class Database:
    # SQLite executes the actual credit SQL offline; a write transaction supplies
    # its locking equivalent. MariaDB's FOR UPDATE overlay is checked separately.
    def __init__(self):
        self.db = sqlite3.connect(':memory:', isolation_level=None)
        self.db.executescript('''CREATE TABLE account(account TEXT PRIMARY KEY COLLATE NOCASE,purse INTEGER);
            CREATE TABLE local_topups(request_id TEXT PRIMARY KEY,account TEXT,amount INTEGER);
            INSERT INTO account VALUES('localninja',0),('another',0);''')

    def cursor(self):
        return Cursor(self.db)

    def begin(self):
        self.db.execute('BEGIN IMMEDIATE')

    def commit(self):
        self.db.commit()

    def rollback(self):
        self.db.rollback()


class CreditsTest(unittest.TestCase):
    def setUp(self):
        self.connection = Database()
        self.addCleanup(self.connection.db.close)

    def balance(self):
        return self.connection.db.execute("SELECT purse FROM account WHERE account='localninja'").fetchone()[0]

    def test_credit_and_replayed_form(self):
        self.assertEqual(credit_wallet(self.connection, 'localninja', 10000, 'a' * 32), ('localninja', True))
        self.assertEqual(credit_wallet(self.connection, 'localninja', 10000, 'a' * 32), ('localninja', False))
        self.assertEqual(self.balance(), 10000)
        credit_wallet(self.connection, 'localninja', 500, 'b' * 32)
        self.assertEqual(self.balance(), 10500)

    def test_changed_replay_and_invalid_recipient_do_not_credit(self):
        credit_wallet(self.connection, 'localninja', 500, 'a' * 32)
        with self.assertRaises(ValueError):
            credit_wallet(self.connection, 'localninja', 600, 'a' * 32)
        with self.assertRaises(ValueError):
            credit_wallet(self.connection, 'missing', 600, 'b' * 32)
        self.assertEqual(self.balance(), 500)

    def test_invalid_amount_and_overflow_roll_back(self):
        for amount in (0, -1, 1000001):
            with self.assertRaises(ValueError):
                credit_wallet(self.connection, 'localninja', amount, 'a' * 32)
        self.connection.db.execute("UPDATE account SET purse=? WHERE account='localninja'", (MAX_PENDING,))
        with self.assertRaises(ValueError):
            credit_wallet(self.connection, 'localninja', 1, 'a' * 32)
        self.assertEqual(self.balance(), MAX_PENDING)
        self.assertEqual(self.connection.db.execute('SELECT COUNT(*) FROM local_topups').fetchone()[0], 0)

    def test_page_escapes_fields_and_has_no_password_or_confirmation(self):
        page = topup_page('token', username='"><script>bad()</script>')
        self.assertNotIn('<script>bad()', page)
        self.assertNotIn('type="password"', page)
        self.assertNotIn('confirm(', page)
        self.assertIn('action="/topup"', page)


if __name__ == '__main__':
    unittest.main()
