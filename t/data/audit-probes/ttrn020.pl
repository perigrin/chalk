my $rec = pack("A10 n", "name", 42); my ($nm, $v) = unpack("A10 n", $rec); print "[$nm][$v]", length($rec), "\n";
