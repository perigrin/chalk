my @a = ('ab'); my $r = \$a[0]; (my $x = $a[0]) .= 'z'; print "$x $a[0]\n";
