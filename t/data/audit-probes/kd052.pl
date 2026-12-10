my @a = ('ab'); my $q = \($a[0] .= 'z'); $$q .= 'y'; print "$a[0]\n";
