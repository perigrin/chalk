my %h = (k => 'ab'); my @a = ('cd'); my $x; for my $e (($x = $h{k}), $a[0]) { $e .= 'z' } print "$x $h{k} $a[0]\n";
