sub c1 { my $x = shift; return "t" if $x; () } my @a = grep { defined } c1(0), c1(0); print scalar(@a), "\n";
