my @a = qw(a b); for my $i (0 .. $#a) { $a[$i] = uc $a[$i]; $a[$i] .= $i } print "@a\n";
