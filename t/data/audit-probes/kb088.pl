my @q = (3); my $t = 0; while (defined(my $x = shift @q)) { push @q, $x - 1 if $x > 0; $t += $x } print "$t\n";
