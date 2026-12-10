my @a = (['ab']); (my $x = $a[0][0]) .= 'z'; print "$x $a[0][0]\n";
