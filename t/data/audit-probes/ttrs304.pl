sub c1 { my $x = shift; if ($x) { } else { } } my @a = c1(0); my @b = c1(1); print scalar(@a), scalar(@b), "\n";
