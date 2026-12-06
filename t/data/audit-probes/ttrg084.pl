my $a = [1]; my $b = [$a]; my $c = [$b]; print $c->[0][0] == $a ? "same" : "diff", "\n";
