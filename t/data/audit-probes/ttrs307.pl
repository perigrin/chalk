sub c1 { my $x = shift; while ($x) { $x-- } } my @a = c1(2); print scalar(@a), "\n";
