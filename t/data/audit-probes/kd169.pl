my $r = { k => 1 }; sub g { local $r->{k} = 2; print $r->{k} } g(); print " $r->{k}\n";
