my $s = "\x{100}"; { use bytes; print index($s, "\x{80}"), "\n"; }
