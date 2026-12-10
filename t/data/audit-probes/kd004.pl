my @a = ("x\n", "y\n"); my $r = \@a; chomp(my @l = @a); print "@l|", join('', @a);
