my @a = ('ab'); my $x; my @o = grep { s/a/A/ } ($x = $a[0]); print "@o $x $a[0]\n";
