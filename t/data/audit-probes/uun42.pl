sub c1 { my $x = shift; for (1) { return "t" if $x } () } my @a = c1(0); print scalar(@a), "\n";
