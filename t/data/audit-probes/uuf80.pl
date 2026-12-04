sub c1 { my $x = shift; if ($x == 1) { "one" } elsif ($x == 2) { "two" } } my @r = map { c1($_) // "u" } 1..3; { no warnings; my @l = map { scalar(my @t = c1($_)) } 1..3; print "@r|@l\n"; }
