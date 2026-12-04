sub c1 { my $x = shift; return "t" if $x; map { () } 1..3 } my @a = c1(0); print scalar(@a), "\n";
