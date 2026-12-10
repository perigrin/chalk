my %h = (k => 'ab'); my $x; for my $e ($x = $h{k}) { substr($e, 0, 1) = 'Z'; print "$x\n" }
