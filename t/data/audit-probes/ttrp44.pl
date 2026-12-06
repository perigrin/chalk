my $buf = "abc"; open(my $i, "<", \$buf) or die; local $/ = \1; my @c = <$i>; close $i; print join("-", @c), "\n";
