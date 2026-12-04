sub c1 { my $x = shift; for my $i (1..3) { return $i if $i == $x } () } my @a = (c1(2), c1(9)); print scalar(@a), "@a\n";
