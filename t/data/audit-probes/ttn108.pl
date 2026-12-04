sub c1 { my $x = shift; return "t" if $x; ((), undef) } my @a = c1(0); print scalar(@a), "\n";
