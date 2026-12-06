my $buf = "l1\nl2\n"; open(my $i, "<", \$buf) or die; my @l = <$i>; close $i; print scalar(@l), $l[-1];
