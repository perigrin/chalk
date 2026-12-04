my $s = "\x{100}ab"; { use bytes; print ord(substr($s, 0, 1)), "\n"; }
