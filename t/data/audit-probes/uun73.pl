my $x = [1, 2]; sub g { "@_" } my @l = (scalar(@$x), 7); print "@l\n"; my $s = join ",", scalar(@$x), 7; print "$s\n"; my $c = sub { "@_" }; print $c->(scalar(@$x)), "\n";
