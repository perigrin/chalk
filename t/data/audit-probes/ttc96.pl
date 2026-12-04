my $s = "ab"; my $n = (my ($p, $q) = $s =~ /(a)(b)?/); my $m = (my ($r) = "zz" =~ /(a)/); print "$n$m\n";
