my $r; $r->[1]{k}[0] = "v"; my $t = ref($r) . ref($r->[1]) . ref($r->[1]{k}) . scalar(@$r) . (defined $r->[0] ? "d" : "u"); my @e; my $c = $e[3][1]; print "$t|", scalar(@e), "\n";
