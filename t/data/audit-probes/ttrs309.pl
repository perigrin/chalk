sub c1 { my $x = shift; eval { } } my @a = c1(0); print scalar(@a), "\n";
