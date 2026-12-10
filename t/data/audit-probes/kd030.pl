use feature 'bitwise'; my @a = ('ab'); (my $x = $a[0]) ^.= '  '; print "$x $a[0]\n";
