import os
import unittest
from unittest import mock

from haproxy.config import PID_FILE
from haproxy.main import create_pid_file


class CreatePidFileTestCase(unittest.TestCase):
    @mock.patch("haproxy.main.save_to_file")
    def test_create_pid_file(self, mock_save_to_file):
        pid = str(os.getpid())
        self.assertEqual(pid, create_pid_file())
        mock_save_to_file.assert_called_once_with(PID_FILE, pid)
