my %h = (p => { a => 1, b => 2 }); my ($a, $b) = @{ $h{p} }{qw(a b)}; $a++; print "$a $b $h{p}{a}\n";
