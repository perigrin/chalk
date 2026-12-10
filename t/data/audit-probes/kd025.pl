my @a = ('ab'); my $x; substr($x = $a[0], 0, 1, 'Z'); print "$x $a[0]\n";
