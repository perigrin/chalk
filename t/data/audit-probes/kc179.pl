my @a = (2); my $r = \$a[0]; (my $x = $a[0]) *= 5; (my $w = $a[0])--; print "$x $w $a[0]\n";
