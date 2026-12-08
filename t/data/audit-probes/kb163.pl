my @a = ('abc', 'd'); (my $t = $a[0]) =~ tr/a-z/A-Z/; print "@a $t\n";
