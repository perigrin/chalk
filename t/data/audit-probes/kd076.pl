my @a = ('ab'); sub g { $_[0] } my $x = g($a[0]); $x .= 'z'; print "$x $a[0]\n";
