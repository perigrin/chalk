my %h = (a => 'ab', b => 'cb'); s/b/B/ for (my ($x, $y) = ($h{a}, $h{b})); print "$x $y $h{a} $h{b}\n";
