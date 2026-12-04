my $x = [1]; my $s = join ",", scalar(@$x), do { push @$x, 9; "d" }; print "$s\n";
