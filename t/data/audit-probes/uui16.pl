my $s = "x=1,y=2"; my $ok = (my ($p, $q) = $s =~ /(x)=(\d)/); print $ok ? "t" : "f", "[$ok]\n";
