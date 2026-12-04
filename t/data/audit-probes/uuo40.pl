my $x = [1, 2]; my @l = (scalar(@$x)); print "@l\n"; my $c = sub { $_[0] }; print $c->(scalar(@$x)), "\n";
