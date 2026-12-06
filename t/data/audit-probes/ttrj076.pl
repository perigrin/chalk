sub t { my $x = shift; return () if $x == 0; return ($x, t($x - 1)) } my @a = t(3); print "@a\n";
