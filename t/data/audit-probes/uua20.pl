my $s = "\x{100}ab"; { use bytes; print length($s), "\n"; } print length($s), "\n";
