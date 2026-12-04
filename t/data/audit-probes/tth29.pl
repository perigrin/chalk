my @w = ("apple", "Bob", "cat", "Dog"); my @u = grep { /^[A-Z]/ } @w; my @l = grep { !/^[A-Z]/ } @w; my @a = grep { /a/i } @w; my $n = grep { /o/ } @w; print "@u|@l|@a|$n\n";
