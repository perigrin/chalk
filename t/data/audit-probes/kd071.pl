my @a = ('ab', 'cd'); my ($x, $y) = @a; $x .= 'z'; $y =~ s/c/C/; print "$x $y @a\n";
