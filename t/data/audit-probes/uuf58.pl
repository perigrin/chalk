my @l = eval { (1, 2, 3) }; my $c = eval { (4, 5, 6) }; my $v = eval { 7 } + 1; my $n = eval { die "x\n" } // "dflt"; print "@l$c$v$n\n";
