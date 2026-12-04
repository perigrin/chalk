my $s = "x=1,y=2"; my $ok = (my ($p, $q) = $s =~ /(z)=(\d)/); print $ok ? "t" : "f", "[$ok]\n";
