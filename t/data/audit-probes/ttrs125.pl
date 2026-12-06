my $x = 1; my @l = grep { $x .= "a"; print "$_;"; 1 } $x; print "@l\n";
