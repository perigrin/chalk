my %t; $t{a}{b} = 1; my $s = $t{a}; $s->{c} = 2; print join(',', sort keys %{ $t{a} }), "\n";
