my $r = {k => 'ab'}; for my $e ($r->{k}) { $r->{k} .= 'y'; print "$e " } print "$r->{k}\n";
