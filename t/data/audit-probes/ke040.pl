our $Y = 'ab'; my $n = grep { $_ .= 'z'; $Y eq 'abz' } $Y; print "$n $Y\n";
