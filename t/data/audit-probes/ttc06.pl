sub c1 { my $x = shift; eval { return "e" if $x; 1 }; () } my @a = c1(1); print scalar(@a), "\n";
