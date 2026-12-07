my $p = pack('NA3n', 258, "abc", 7); my ($n, $s, $m) = unpack('NA3n', $p); print length($p), " $n $s $m\n";
