my $x; my $f = sub { $x }; my @a = ('ab'); ($x = $a[0]) =~ tr/a/A/; chop(my $y = $a[0]); print $f->(), " $y $a[0]\n";
