my %h = (k => 'hello'); my $r = \$h{k}; substr(my $x = $h{k}, 0, 1, 'J'); print "$h{k} $x\n";
