my $x = 1; my $g = sub { $x }; my $s = sub { $x = shift }; $s->(5); print $g->(), " $x\n";
