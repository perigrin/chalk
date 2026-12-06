sub t { my $x = shift; $x ? () : "n" } my @a = t(1); my @b = t(0); print scalar(@a), scalar(@b), "\n";
