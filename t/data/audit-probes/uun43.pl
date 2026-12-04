sub c1 { my $x = shift; $x and die "d\n"; () } my @a = c1(0); print scalar(@a), "\n";
