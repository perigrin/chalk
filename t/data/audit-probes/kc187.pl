my @a = ('ab'); my $t; my $q = \($t = $a[0]); $$q .= 'z'; print "$a[0] $t\n";
