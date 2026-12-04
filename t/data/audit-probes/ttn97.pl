sub c1 { my $x = shift; return "t" if $x; grep { 0 } 1..3 } my @a = c1(0); my $s = c1(0); print scalar(@a), "$s\n";
