sub c1 { my $x = shift; return "t" if $x; () x 3 } my @a = c1(0); print scalar(@a), "\n";
