my $x = 1; (my $t = $x) =~ s/1/7/; ($x = 4) += 2; (my @a = (1, 2))[0] if 0; my $n = (my @b = (5, 6, 7)); ($x .= "a") .= "b"; print "$t$x$n\n";
