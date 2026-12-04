use utf8; my $s = "\x{e9}t\x{e9}"; { use bytes; print length($s), "\n"; } print length($s), "\n";
