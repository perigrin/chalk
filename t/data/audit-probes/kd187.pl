my @s; push @s, { n => $_ } for 1 .. 3; my $top = $s[-1]; $top->{n} .= 'z'; pop @s; print "$top->{n} ", scalar(@s), "\n";
