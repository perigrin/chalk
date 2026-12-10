sub f { $_[0] .= 'z' } my @a = ('ab'); my $x; f($x = $a[0]); print "$x $a[0]\n";
