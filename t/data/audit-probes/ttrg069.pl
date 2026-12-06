my $r = [[1]]; my $s = [@$r]; print $r->[0] == $s->[0] ? "same" : "diff", "\n";
