my $r = {k => [1]}; my %c = %$r; print $r->{k} == $c{k} ? "same" : "diff", "\n";
