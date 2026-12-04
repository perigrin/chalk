sub c1 { my $x = shift; return "t" if $x; () } my @a; push @a, c1(0); push @a, c1(1); print scalar(@a), "\n";
