sub g { my $x = shift; $_[0] .= 'z'; print "$x $_[0] " } my @a = ('ab', 'cd'); g(@a); print "@a\n";
