my @lines = ("a\n", "b\n"); my $r = \@lines; chomp(my @l = @lines); print length($lines[0]), length($l[0]), "\n";
