my %h = (k => 'ab'); my @a = ('cd'); my $x; (($x = $h{k}) = $a[0]) .= 'z'; print "$x $h{k} $a[0]\n";
