my %g; sub node { my $v = shift; return $g{"i$v"} //= { v => $v } } my $a1 = node(1); my $a2 = node(1); print $a1 == $a2 ? 'same' : 'diff', " ", scalar(keys %g), "\n";
