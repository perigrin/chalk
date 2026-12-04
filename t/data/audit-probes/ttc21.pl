sub c1 { my $x = shift; return "t" if $x; () } my @a = map { c1($_) } 0, 1, 0, 1; print scalar(@a), "\n";
