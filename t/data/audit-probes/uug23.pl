my ($a, $b) = (1, 2); for my $v ($a, $b) { $v *= 10 } my ($c, $d) = (1, 2); $_++ for ($c, $d); (my $e = $a) =~ s/0/x/; my @arr = (1); ($_ *= 3) for @arr; print "$a$b$c$d$e@arr\n";
