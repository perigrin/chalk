my @a = ('a', 'b'); my $s = sprintf '%s%s%s', @a, $a[0] .= 'x'; print "$s\n";
