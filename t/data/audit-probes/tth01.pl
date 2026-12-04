my $s = "aaaa"; my @r = ($s =~ /^(a{2,3})(a*)$/); my @t = ($s =~ /^(a{2,3}?)(a*)$/); my @u = ($s =~ /^(a{5,})?(a*)$/); print "@r|@t|", defined $u[0] ? "d" : "u", $u[1], "\n";
