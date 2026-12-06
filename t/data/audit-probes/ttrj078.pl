sub t { my $x = shift; $x == 0 ? () : ($x, t($x - 1)) } my @a = t(3); print scalar(@a), "@a\n";
